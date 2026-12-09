.bail on
.timeout 5000
BEGIN IMMEDIATE;
CREATE TEMP TABLE fb2_preflight (ok INTEGER CHECK (ok = 1));

-- Refuse to replace an existing FB2 registration owned by another package.
INSERT INTO fb2_preflight
SELECT NOT EXISTS (
    SELECT 1 FROM associations
    WHERE interface = 'application' AND contentId = 'MT:application/fb2'
      AND handlerId <> 'com.github.koreader.kpvbooklet.fb2'
);
INSERT INTO fb2_preflight
SELECT EXISTS (SELECT 1 FROM handlerIds WHERE handlerId = 'com.github.koreader.kpvbooklet.fb2')
    OR NOT EXISTS (
        SELECT 1 FROM extenstions WHERE ext = 'fb2' OR mimetype = 'MT:application/fb2'
        UNION ALL SELECT 1 FROM mimetypes WHERE ext = 'fb2' OR mimetype = 'MT:application/fb2'
        UNION ALL SELECT 1 FROM associations WHERE lower(contentId) IN ('gl:*.fb2','mt:application/fb2')
    );

INSERT OR IGNORE INTO handlerIds (handlerId)
VALUES ('com.github.koreader.kpvbooklet.fb2');
INSERT OR REPLACE INTO properties (handlerId, name, value) VALUES
    ('com.github.koreader.kpvbooklet.fb2', 'jar', '/var/local/kpvbooklet-fb2/KPVBookletFB2.jar'),
    ('com.github.koreader.kpvbooklet.fb2', 'lipcId', 'com.github.koreader.kpvbooklet.fb2'),
    ('com.github.koreader.kpvbooklet.fb2', 'extend-start', 'Y'),
    ('com.github.koreader.kpvbooklet.fb2', 'default-chrome-style', 'NH'),
    ('com.github.koreader.kpvbooklet.fb2', 'supportedOrientation', 'URL');
INSERT OR IGNORE INTO mimetypes (ext, mimetype) VALUES ('fb2', 'MT:application/fb2');
INSERT OR IGNORE INTO extenstions (ext, mimetype) VALUES ('fb2', 'MT:application/fb2');
INSERT OR IGNORE INTO associations (handlerId, interface, contentId, defaultAssoc) VALUES
    ('com.lab126.generic.extractor', 'extractor', 'GL:*.fb2', 'true'),
    ('com.github.koreader.kpvbooklet.fb2', 'application', 'MT:application/fb2', 'true');
COMMIT;
