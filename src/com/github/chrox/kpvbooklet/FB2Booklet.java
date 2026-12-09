package com.github.chrox.kpvbooklet;

import com.amazon.ebook.booklet.reader.ReaderBooklet;
import com.github.chrox.kpvbooklet.util.Log;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.net.URI;
import java.util.Locale;

public final class FB2Booklet extends ReaderBooklet {
    private static final File USERSTORE = new File("/mnt/us");
    private static final File READER_HOME = new File(USERSTORE, "hackedupreader");
    private static final File READER = new File(READER_HOME, "bin/cr3");
    private Process reader;

    @Override
    public synchronized void start(URI contentURI) {
        stopReader();
        try {
            File book = bookFile(contentURI);
            ProcessBuilder command = new ProcessBuilder(READER.getPath(), book.getPath());
            command.directory(READER_HOME);
            command.redirectErrorStream(true);
            if (!command.environment().containsKey("DISPLAY")) {
                command.environment().put("DISPLAY", ":0");
            }
            final Process process = command.start();
            reader = process;
            Thread monitor = new Thread(new Runnable() {
                @Override
                public void run() {
                    waitForReader(process);
                }
            }, "HackedUpReader");
            monitor.start();
        } catch (IOException | SecurityException error) {
            Log.INSTANCE.println("Could not start HackedUpReader: " + error);
            returnToLibrary();
        }
    }

    private static File bookFile(URI uri) throws IOException {
        if (uri == null || uri.getPath() == null
                || (uri.getScheme() != null && !"file".equalsIgnoreCase(uri.getScheme()))
                || uri.getAuthority() != null) {
            throw new IOException("Expected a local file URI");
        }
        File path = new File(uri.getPath()).getCanonicalFile();
        if (!path.getPath().startsWith(USERSTORE.getCanonicalPath() + File.separator)
                || !path.getName().toLowerCase(Locale.ROOT).endsWith(".fb2")
                || !path.isFile()) {
            throw new IOException("Expected an FB2 file on the Kindle userstore");
        }
        return path;
    }

    private void waitForReader(Process process) {
        try (InputStream output = process.getInputStream()) {
            byte[] buffer = new byte[4096];
            int size;
            while ((size = output.read(buffer)) != -1) {
                Log.INSTANCE.write(buffer, 0, size);
            }
            Log.INSTANCE.println("HackedUpReader exit status: " + process.waitFor());
        } catch (IOException error) {
            Log.INSTANCE.println("Could not read HackedUpReader output: " + error);
        } catch (InterruptedException error) {
            Thread.currentThread().interrupt();
        } finally {
            synchronized (this) {
                if (reader == process) {
                    stopReader();
                    returnToLibrary();
                }
            }
        }
    }

    @Override
    public synchronized void stop() {
        stopReader();
        super.stop();
    }

    private void stopReader() {
        if (reader != null) {
            reader.destroy();
            reader = null;
        }
    }

    private static void returnToLibrary() {
        try {
            new ProcessBuilder("/usr/bin/lipc-set-prop", "com.lab126.appmgrd", "backward", "0").start();
        } catch (IOException | SecurityException error) {
            Log.INSTANCE.println("Could not return to the Kindle library: " + error);
        }
    }
}
