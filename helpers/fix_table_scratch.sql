-- Fixing provided `periodic_table` database

-- Rename `weight` column `atmoic_mass`
ALTER TABLE properties RENAME COLUMN weight TO atomic_mass;
/* Oops... Had to fix mis-typed 
ALTER TABLE properties RENAME COLUMN weight TO atmoic_mass;
ALTER TABLE properties RENAME COLUMN atmoic_mass TO atomic_mass;
*/

-- Rename `melting_point` column to `melting_point_celsius`
ALTER TABLE properties RENAME COLUMN melting_point TO melting_point_celsius;

-- Rename `boiling_point` column to `boiling_point_celsius`
ALTER TABLE properties RENAME COLUMN boiling_point TO boiling_point_celsius;

-- Make `melting_point_celsius` and `boiling_point_celsius` columns `NOT NULL`
ALTER TABLE properties ALTER COLUMN melting_point_celsius SET NOT NULL;
ALTER TABLE properties ALTER COLUMN boiling_point_celsius SET NOT NULL;


-- Make `symbol` and `name` columns `UNIQUE` in `elements` table
-- Make `symbol` and `name` columns `NOT NULL`
ALTER TABLE elements ADD UNIQUE (symbol, name);
ALTER TABLE elements ALTER COLUMN symbol SET NOT NULL;
ALTER TABLE elements ALTER COLUMN name SET NOT NULL;

-- `properties.atomic_number` Foreign Key references `elements.atomic_number`
ALTER TABLE properties ADD CONSTRAINT fk_properties_elements FOREIGN KEY(atomic_number) REFERENCES elements(atomic_number);


-- Create `types` table
CREATE TABLE types(
  type_id INT PRIMARY KEY,
  type VARCHAR(15) NOT NULL
);

-- Insert 3 types into `types` table matching the different types from properties
INSERT INTO types(type_id, type) VALUES
(1, 'metal'),
(2, 'metalloid'),
(3, 'nonmetal');

-- Add `type_id` ( as `INT` and `NOT NULL`) to `properties` table that references `types.type_id`
-- **NOTE** - Data already exists in `properties`, so doesn't know how to handle `NOT NULL` value without stating a `DEFAULT` value first
ALTER TABLE properties ADD COLUMN type_id INT NOT NULL DEFAULT 1 REFERENCES types(type_id);

-- Update `type_id` in `properties` to match correct values in `types`
-- SEE `./fix_types.sh`

-- Update `symbol` in `elements to have the first letter capitalized
-- *TODO*: Should the column be updated to have `USING` to set each to be `INITCAP`? Or does that not work as one might think?
UPDATE elements SET symbol = INITCAP(symbol); -- INITCAP will capitalize the first letter within all words

-- Fix `atomic_mass` column to have no trailing `0`'s
ALTER TABLE properties ALTER COLUMN atomic_mass TYPE DECIMAL USING TRIM(TRAILING '0' FROM atomic_mass::TEXT)::DECIMAL; -- helps to trim existing values while recasting the type

-- Add mentioned new elements
-- Flourine
INSERT INTO elements(atomic_number, symbol, name) VALUES (9, 'F', 'Fluorine');
INSERT INTO properties(atomic_number, type, atomic_mass, melting_point_celsius, boiling_point_celsius, type_id) VALUES
(9, 'nonmetal', 18.998, -220, -188.1, 3);

-- Neon
INSERT INTO elements(atomic_number, symbol, name) VALUES (10, 'Ne', 'Neon');
INSERT INTO properties(atomic_number, type, atomic_mass, melting_point_celsius, boiling_point_celsius, type_id) VALUES
(10, 'nonmetal', 20.18, -248.6, -246.1, 3);

-- Drop `atomic_number` `1000` from tables -- REMEMBER ORDER MATTERS due to Foreign Key
DELETE FROM properties WHERE atomic_number = 1000;
DELETE FROM elements WHERE atomic_number = 1000;


-- Drop `type` from `properties` table now that `type_id` references `types` table
ALTER TABLE properties DROP COLUMN type;

