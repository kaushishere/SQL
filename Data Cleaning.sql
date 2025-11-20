-- Data Cleaning

-- The following can be run once you have created a new schema from the layoff.csv
SELECT *
FROM layoffs;

# create a copy of the raw data
CREATE TABLE layoffs_staging
LIKE layoffs;

INSERT layoffs_staging
SELECT *
FROM layoffs;

SELECT *
FROM layoffs_staging;

-- 1. Remove Duplicates

# identify
WITH duplicates_cte AS
(
SELECT *,
ROW_NUMBER() OVER(PARTITION BY `layoffs_staging`.`company`,
    `layoffs_staging`.`location`,
    `layoffs_staging`.`industry`,
    `layoffs_staging`.`total_laid_off`,
    `layoffs_staging`.`percentage_laid_off`,
    `layoffs_staging`.`date`,
    `layoffs_staging`.`stage`,
    `layoffs_staging`.`country`,
    `layoffs_staging`.`funds_raised_millions`) AS row_num
FROM layoffs_staging
)
SELECT *
FROM duplicates_cte
WHERE row_num != 1;

# now delete
WITH duplicates_cte AS
(
SELECT *,
ROW_NUMBER() OVER(PARTITION BY `layoffs_staging`.`company`,
    `layoffs_staging`.`location`,
    `layoffs_staging`.`industry`,
    `layoffs_staging`.`total_laid_off`,
    `layoffs_staging`.`percentage_laid_off`,
    `layoffs_staging`.`date`,
    `layoffs_staging`.`stage`,
    `layoffs_staging`.`country`,
    `layoffs_staging`.`funds_raised_millions`) AS row_num
FROM layoffs_staging
)
DELETE
FROM duplicates_cte
WHERE row_num != 1;

# notice CTEs are not updatable, we must DELETE directly from a table. I will create a new table from the CTE
CREATE TABLE layoffs_staging2 AS
WITH duplicates_cte AS
(
SELECT *,
ROW_NUMBER() OVER(PARTITION BY `layoffs_staging`.`company`,
    `layoffs_staging`.`location`,
    `layoffs_staging`.`industry`,
    `layoffs_staging`.`total_laid_off`,
    `layoffs_staging`.`percentage_laid_off`,
    `layoffs_staging`.`date`,
    `layoffs_staging`.`stage`,
    `layoffs_staging`.`country`,
    `layoffs_staging`.`funds_raised_millions`) AS row_num
FROM layoffs_staging
)
SELECT *
FROM duplicates_cte;

DELETE
FROM layoffs_staging2
WHERE row_num != 1;

# verify your delete
SELECT *
FROM layoffs_staging2
WHERE row_num != 1;


-- 2. Standardise Data

# company column needs white-space removed
SELECT company, TRIM(company)
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET company = TRIM(company);
# verify changes
SELECT company
FROM layoffs_staging2;

# industry column has values that should be regarded as the same but are spelt in different ways
SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY industry;

SELECT industry
FROM layoffs_staging2
WHERE industry LIKE 'crypto%';

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'crypto%';
# verify changes
SELECT DISTINCT industry
FROM layoffs_staging2
WHERE industry LIKE 'crypto%';

# country column has two different spellings for 'United States'
SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY 1;

UPDATE layoffs_staging2
SET country = 'United States'
WHERE country = 'United States.';

SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY 1;

# convert date column from text type to date type
SELECT `date`, STR_TO_DATE(`date`,'%m/%d/%Y')
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`,'%m/%d/%Y');

SELECT *
FROM layoffs_staging2;

# NOTICE the date column is still text type. following command will change it to a date type
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

# you can only modify to date type after you have got it in the format '%Y-%m-%d'


-- 3. Check for NULL/blank values and impute as necessary

# impute any blank industry values as NULL
UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

SELECT t1.industry, t2.industry
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

# now we can update industry values
UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

# only one null industry value
SELECT *
FROM layoffs_staging2
WHERE industry IS NULL;

SELECT *
FROM layoffs_staging2
WHERE company LIKE 'Bally%';

# delete rows with no useful info
DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;

-- 4. Remove unnecessary columns
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

SELECT *
FROM layoffs_staging2;