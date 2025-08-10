-- Data Cleaning Project by Lwazisile Mhlambi 

#1 View all data in the "Layoffs" database 
select *
from layoffs;

#2 Create a duplicate of the dataset

-- 2a) Create Table Duplicate
Create Table layoffs_staging
Like layoffs;

-- 2b) Insert The Duplicate Data
Insert layoffs_staging
Select *
From layoffs;
    
-- 2c) Creating a partition to show row number
Select *,
Row_Number () Over (
Partition By company, industry, total_laid_off, percentage_laid_off,`date`) as Row_Num
From layoffs_staging; 

-- 2d) Showcasing the duplicates
With duplicate_cte as
(
Select *,
Row_Number () Over (
Partition By company, location, industry, 
total_laid_off, percentage_laid_off,`date`, 
stage, country, funds_raised_millions) as Row_Num
From layoffs_staging
)  
Select *
From duplicate_cte
Where Row_Num > 1;
 
 -- 2e) Viewing the company that has duplicates
 Select * 
 from layoffs_staging
 where company = 'Casper';

-- 2f) Creating a duplicate of layoff_staging to insert "row_num" as a column
CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` Int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 2g) Checking the table (blank)
Select *
from layoffs_staging2;

-- 2h) Inserting the partition into the new table
Insert Into layoffs_staging2
Select *,
Row_Number () Over (
Partition By company, location, industry, 
total_laid_off, percentage_laid_off,`date`, 
stage, country, funds_raised_millions) as Row_Num
From layoffs_staging;

-- 2i) Checking for inserted data (data inserted)
Select *
from layoffs_staging2;

-- 2j) Looking for duplicates within the dataset
Select *
from layoffs_staging2
Where row_num > 1;

-- 2k) Removing duplicates from the dataset
Delete
from layoffs_staging2
Where row_num > 1;

-- 2l) Checking if duplicate deletion was done
Select *
From layoffs_staging2
Where row_num > 1;
    
#3 Standardising the data

-- 3a) Using trim function to remove whites spaces
select company, trim(company)
from layoffs_staging2;

-- 3b) Updating the table to factor the trim
update layoffs_staging2
set company = trim(company);

-- 3c) Checking if the update is effect
select company, trim(company)
from layoffs_staging2;

-- 3d) Checking the different industries
select distinct industry
from layoffs_staging2
order by 1;

-- 3e) After spotting inconsistencies with "cryptocurrency" industry, now to check entries like crypto
select *
from layoffs_staging2
where industry like 'Crypto%';

-- 3f) Updating the inconsistent entries
Update layoffs_staging2
Set industry = 'Crypto'
where industry like 'Crypto%';

-- 3g) Checking for the updates (Crypto is now fine)
Select distinct industry
from layoffs_staging2;

-- 3h) Checking location column
select distinct location
from layoffs_staging2
order by 1;

-- 3i) Checking country column
select distinct country
from layoffs_staging2
order by 1;

-- 3j) Rectifying issue found in country column (United States)
select distinct country, trim(trailing '.' from country)
from layoffs_staging2
order by 1;

-- 3k) Updating the table by applying the fix
  Update layoffs_staging2
  Set country = trim(trailing '.' from country)
  Where country like 'United States%';

-- 3l) Checking if the fix has been applied
select distinct country, trim(trailing '.' from country)
from layoffs_staging2
order by 1;

-- 3m) Looking at date column
select `date`
from layoffs_staging2;

--  3n) Fixing Date Column (Date column is a text instead of a date)
select `date`, str_to_date(`date`, '%m/%d/%Y')
from layoffs_staging2;

--  3o) Updating date coulumn
update layoffs_staging2
set `date` = str_to_date(`date`, '%m/%d/%Y');

-- 3p) Checking for the fix
select `date`
from layoffs_staging2;

-- 3q) Changing the data type of the date column
alter table layoffs_staging2
modify column `date` date;

-- 3r) Checking the table for the fix
select *
from layoffs_staging2;

#4 Removing blank and null values

-- 4a) Checking Industry column for null or blank values
select *
from layoffs_staging2
where industry is null
or industry = '';

-- 4b) Airbnb has null or blank values
select *
from layoffs_staging2
where company = 'Airbnb';

-- 4c) Checking the industry column using a self join for null and blank columns
select t1.industry, t2.industry
from layoffs_staging2 t1
join layoffs_staging2 t2
	on t1.company = t2.company and t1.location = t2.location
where (t1.industry is null or t1.industry = '')
and t2.industry is not null;

-- 4d) Updating industry column by replacing blank values with nulls
update layoffs_staging2
set industry = null
where industry = '';

-- 4e) Updating the null or blanks by populating them
update layoffs_staging2 t1
join layoffs_staging2 t2
	on t1.company = t2.company
set t1.industry = t2.industry
where t1.industry is null
and t2.industry is not null;

-- 4f) Checking for the null or blank values
select t1.industry, t2.industry
from layoffs_staging2 t1
join layoffs_staging2 t2
	on t1.company = t2.company and t1.location = t2.location
where (t1.industry is null or t1.industry = '')
and t2.industry is not null;

-- 4g) Repeat check for industries with nulls or blanks
select *
from layoffs_staging2
where industry is null
or industry = '';

-- 4h) Bally's Interactive has null values, now checking for other entries of that company
select *
from layoffs_staging2
where company like 'Bally%';

-- 4i) Checking total and percentage laid off columns for null values
select *
from layoffs_staging2
where total_laid_off is null and percentage_laid_off is null;

-- 4j) Removing null values only where percentage laid off and total laid off is null
Delete
From layoffs_staging2
Where total_laid_off is null
And percentage_laid_off is null;

-- 4k) Checking if nulls were removed
select *
from layoffs_staging2;

-- 4l) Removing the row_num column
Alter table layoffs_staging2
Drop column row_num;









    