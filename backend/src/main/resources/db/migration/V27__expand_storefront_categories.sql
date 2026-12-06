INSERT INTO category(code, name) VALUES
    ('textbooks', 'Textbooks'),
    ('hygiene', 'Cleaning & hygiene'),
    ('bags', 'School bags & pencil cases'),
    ('education', 'Educational resources'),
    ('adhesives', 'Adhesives'),
    ('covers', 'Laminating & book covers'),
    ('technology', 'Technology accessories'),
    ('whiteboards', 'Whiteboards & accessories')
ON CONFLICT (code) DO NOTHING;

WITH classified AS (
    SELECT p.id, CASE
        WHEN p.legacy_id LIKE 'textbook-dec2026-%' OR p.specifications ? 'ISBN'
            THEN 'textbooks'
        WHEN p.name ~* '(tissues?|toilet rolls?|wet wipes|hand wipes|hand wash|dittol|dettol|vaseline|duster yellow)'
            THEN 'hygiene'
        WHEN p.name ~* '(pencil (bag|case)|book bag|homework bag|chair.?bag|ritebox pencil)'
            THEN 'bags'
        WHEN p.name ~* '(puzzle|building blocks|abacus|flash.?cards|bean bags)'
            THEN 'education'
        WHEN p.name ~* '(glue|adhesive|clear tape)'
            THEN 'adhesives'
        WHEN p.name ~* '(laminat|book cover)'
            THEN 'covers'
        WHEN p.name ~* '(flash memory drive|usb flash drive|usb memory)'
            THEN 'technology'
        WHEN p.name ~* '(white.?board|white slate|blackboard duster|board duster|green.felt duster|black and white board|v board master)'
            THEN 'whiteboards'
    END AS category_code
    FROM product p
    WHERE p.active
)
UPDATE product p
SET category_id = c.id, updated_at = now()
FROM classified m JOIN category c ON c.code = m.category_code
WHERE p.id = m.id AND p.category_id <> c.id;
