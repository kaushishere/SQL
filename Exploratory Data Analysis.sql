-- Simple EDA

# Total laid off grouped by...
SELECT industry, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC;

SELECT stage, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY stage
ORDER BY 2 DESC;

SELECT company, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;

SELECT YEAR(date), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY YEAR(date)
ORDER BY 1;

SELECT company, SUM(total_laid_off) as total_off,
ROW_NUMBER() OVER(ORDER BY SUM(total_laid_off) DESC) AS row_num
FROM layoffs_staging2
GROUP BY company;

-- Intermediate EDA

# we want a rolling total of layoffs for each month
with monthly_totals as
(
select substring(date, 1, 7) as `month`, SUM(total_laid_off) as total_laid_off
from layoffs_staging2
group by `month`
having month is not null
order by `month`
)
select *,
sum(total_laid_off) over(order by `month`) as rolling_total
from monthly_totals;

-- Advanced EDA

# for each year, we want to rank companies by how many they laid off. companies that laid off a lot will have a rank closer to 1
# then we filter the CTE to return the top 5 companies that laid off the most staff in each year
with companies_ranked as
(
select year(date) as `year`, company, total_laid_off,
rank() over(partition by year(date) order by total_laid_off desc) as `rank`
from layoffs_staging2
having `year` is not null
)
select *
from companies_ranked
where `rank` <= 5
