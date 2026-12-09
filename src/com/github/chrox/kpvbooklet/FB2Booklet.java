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
        if (contentURI != null) {
            Log.INSTANCE.println("Reader request: " + contentURI.getScheme() + " path " + contentURI.getPath());
        }
        try {
            File book = bookFile(contentURI, USERSTORE);
            ProcessBuilder command = new ProcessBuilder(READER.getPath(), book.getPath());
            command.directory(READER_HOME);
            command.redirectErrorStream(true);
            if (!command.environment().containsKey("DISPLAY")) {
                command.environment().put("DISPLAY", ":0");
            }
            final Process process = command.start();
            Log.INSTANCE.println("Started HackedUpReader for " + book.getName());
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

    static File bookFile(URI uri, File userstore) throws IOException {
        String path = uri == null ? null : uri.getPath();
        if (path == null || !path.startsWith("/")) {
            String scheme = uri == null ? "none" : uri.getScheme();
            throw new IOException("Book URI has no absolute file path (scheme " + scheme + ")");
        }
        // Use the Kindle URI's path as a local filename, without dereferencing the URI.
        File book = new File(path).getCanonicalFile();
        if (!book.getPath().startsWith(userstore.getCanonicalPath() + File.separator)) {
            throw new IOException("Book URI points outside the Kindle userstore");
        }
        if (!book.getName().toLowerCase(Locale.ROOT).endsWith(".fb2") || !book.isFile()) {
            throw new IOException("Book URI does not point to an existing FB2 file");
        }
        return book;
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
