USE world_layoffs;

-- Exploratory Data Analysis --
-- Checking the maximum that was laid off --
SELECT
	MAX(total_laid_off)
FROM
	layoffs_staging2;

-- Checking the percentage to see how big the layoffs were --
SELECT
	MAX(percentage_laid_off),
	MIN(percentage_laid_off)
FROM
	layoffs_staging2
WHERE
	percentage_laid_off IS NOT NULL;

-- Which companies laid off 100 percent of their staff --
-- Ordered by funds_raised_millions to see how big the companies were --
SELECT
	*
FROM
	layoffs_staging2
WHERE
	percentage_laid_off = 1
ORDER BY
	funds_raised_millions DESC;

-- Companies with the biggest single layoff --
SELECT
	company,
	`date`,
	total_laid_off
FROM
	layoffs_staging2
ORDER BY
	3 DESC
LIMIT
	5;

-- Companies with the most total layoffs --
SELECT
	company,
	SUM(total_laid_off)
FROM
	layoffs_staging2
GROUP BY
	company
ORDER BY
	2 DESC
LIMIT
	10;

-- By location --
SELECT
	location,
	SUM(total_laid_off)
FROM
	layoffs_staging2
GROUP BY
	location
ORDER BY
	2 DESC
LIMIT
	10;

-- Total layoffs by country --
SELECT
	country,
	SUM(total_laid_off)
FROM
	layoffs_staging2
GROUP BY
	country
ORDER BY
	2 DESC;

-- Total layoffs by year --
SELECT
	YEAR(`date`) AS years,
	SUM(total_laid_off)
FROM
	layoffs_staging2
WHERE
	`date` IS NOT NULL
GROUP BY
	YEAR(`date`)
ORDER BY
	1 ASC;

-- Total layoffs by industry --
SELECT
	industry,
	SUM(total_laid_off)
FROM
	layoffs_staging2
WHERE
	industry IS NOT NULL
GROUP BY
	industry
ORDER BY
	2 DESC;

-- Total layoffs by funding stage --
SELECT
	stage,
	SUM(total_laid_off)
FROM
	layoffs_staging2
WHERE
	stage IS NOT NULL
GROUP BY
	stage
ORDER BY
	2 DESC;

-- Companies with the most layoffs per year --
WITH
	Company_Year AS (
		SELECT
			company,
			YEAR(`date`) AS years,
			SUM(total_laid_off) AS total_laid_off
		FROM
			layoffs_staging2
		WHERE
			`date` IS NOT NULL
		GROUP BY
			company,
			YEAR(`date`)
	),
	Company_Year_Rank AS (
		SELECT
			company,
			years,
			total_laid_off,
			DENSE_RANK() OVER (
				PARTITION BY
					years
				ORDER BY
					total_laid_off DESC
			) AS ranking
		FROM
			Company_Year
	)
SELECT
	company,
	years,
	total_laid_off,
	ranking
FROM
	Company_Year_Rank
WHERE
	ranking <= 3
ORDER BY
	years ASC,
	total_laid_off DESC;

-- Rolling total of layoffs per month --
WITH
	DATE_CTE AS (
		SELECT
			SUBSTRING(`date`, 1, 7) AS dates,
			SUM(total_laid_off) AS total_laid_off
		FROM
			layoffs_staging2
		WHERE
			`date` IS NOT NULL
		GROUP BY
			dates
	)
SELECT
	dates,
	total_laid_off,
	SUM(total_laid_off) OVER (
		ORDER BY
			dates ASC
	) AS rolling_total_layoffs
FROM
	DATE_CTE
ORDER BY
	dates ASC;
