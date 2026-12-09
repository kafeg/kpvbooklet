.bail on
.timeout 5000
BEGIN IMMEDIATE;
DELETE FROM associations
WHERE handlerId = 'com.github.koreader.kpvbooklet.fb2';
DELETE FROM associations
WHERE handlerId = 'com.lab126.generic.extractor' AND interface = 'extractor' AND contentId = 'GL:*.fb2'
    AND EXISTS (SELECT 1 FROM handlerIds WHERE handlerId = 'com.github.koreader.kpvbooklet.fb2')
    AND NOT EXISTS (SELECT 1 FROM associations WHERE contentId = 'MT:application/fb2');
DELETE FROM mimetypes
WHERE ext = 'fb2' AND mimetype = 'MT:application/fb2'
    AND EXISTS (SELECT 1 FROM handlerIds WHERE handlerId = 'com.github.koreader.kpvbooklet.fb2')
    AND NOT EXISTS (SELECT 1 FROM associations WHERE contentId = 'MT:application/fb2');
DELETE FROM extenstions
WHERE ext = 'fb2' AND mimetype = 'MT:application/fb2'
    AND EXISTS (SELECT 1 FROM handlerIds WHERE handlerId = 'com.github.koreader.kpvbooklet.fb2')
    AND NOT EXISTS (SELECT 1 FROM associations WHERE contentId = 'MT:application/fb2');
DELETE FROM properties WHERE handlerId = 'com.github.koreader.kpvbooklet.fb2';
DELETE FROM handlerIds WHERE handlerId = 'com.github.koreader.kpvbooklet.fb2';
COMMIT;
