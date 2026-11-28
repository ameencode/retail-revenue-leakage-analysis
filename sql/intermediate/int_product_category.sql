-- intermediate.int_product_category
-- One category per product, from keywords in its most common description.
-- Rules are checked in order and the first match wins; unmatched products are 'Other'.
-- \m and \M mark the start and end of a word, so 'CUP' does not match 'CUPCAKE'.

DROP TABLE IF EXISTS intermediate.int_product_category;

CREATE TABLE intermediate.int_product_category AS

WITH descriptions AS (
    SELECT
        product_id,
        MODE() WITHIN GROUP (ORDER BY product_description) AS description
    FROM staging.stg_transactions
    WHERE line_type = 'product' AND product_description IS NOT NULL
    GROUP BY product_id
)

SELECT
    product_id,
    description,
    CASE
        WHEN description ~* '\m(CHRISTMAS|XMAS|ADVENT|SANTA|REINDEER|EASTER)\M'
            THEN 'Seasonal'
        WHEN description ~* '\m(LIGHTS?|CANDLES?|LANTERNS?|LAMPS?|CHANDELIER)\M'
            THEN 'Lighting & candles'
        WHEN description ~* '\mBAGS?\M'
            THEN 'Bags'
        WHEN
            description ~* '\m(MUGS?|CUPS?|PLATES?|BOWLS?|JARS?|TINS?|TEA|CAKE|CAKESTAND)\M'
            OR description ~* '\m(NAPKINS?|SPOONS?|BOTTLES?|KITCHEN|LUNCH|BAKING|COASTERS?)\M'
            THEN 'Kitchen & tableware'
        WHEN
            description ~* '\m(CARDS?|PAPER|NOTEBOOKS?|PENS?|PENCILS?|WRAP|STICKERS?)\M'
            OR description ~* '\m(TAPE|RIBBONS?|ENVELOPES?|STATIONERY|CRAFT)\M'
            THEN 'Stationery & cards'
        WHEN description ~* '\m(TOYS?|GAMES?|DOLLS?|DOLLY|CHILDRENS|KIDS|PUZZLES?|JIGSAW)\M'
            THEN 'Toys & kids'
        WHEN description ~* '\m(NECKLACE|BRACELET|EARRINGS?|PURSE|UMBRELLA|SCARF|HAIR)\M'
            THEN 'Fashion & accessories'
        WHEN
            description ~* '\m(SIGNS?|FRAMES?|CLOCKS?|CUSHIONS?|HEARTS?|DOORMATS?|MIRRORS?)\M'
            OR description ~* '\m(VASES?|HOOKS?|DECORATIONS?|ORNAMENTS?|GARLANDS?|BUNTING)\M'
            OR description ~* '\m(DOORSTOPS?|BOX|BOXES|WREATHS?)\M'
            THEN 'Home decor'
        ELSE 'Other'
    END AS category
FROM descriptions;

ALTER TABLE intermediate.int_product_category ADD PRIMARY KEY (product_id);
