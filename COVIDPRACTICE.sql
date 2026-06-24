 
 use sys

select Location, date, total_cases, total_deaths,
 population
 from coviddeaths_mysql_ready
 order by 1, 2
  -- \\
 select *
 from coviddeaths_mysql_ready
 where continent is not null
 order by 3, 4
 
 -- Looking at Total cases vs Total Deaths
 
 
select Location, date, total_cases, total_deaths, (total_deaths/total_cases) * 100 as DeathPercentage
from coviddeaths_mysql_ready cmr 
where location like '%Ukraine  %'
order by 1, 2


-- Looking at Total Cases vs Population
-- Show what percentege of population got Covid
select Location, date, Population, total_cases, (total_cases/Population) * 100 as DeathPercentage
from coviddeaths_mysql_ready cmr 
where location like '%states%'
order by  2


-- Looking at Countries with highest infection Rate compared to Population
select Location, Population, MAX(total_cases) as HighestInfectionCount,
MAX((total_cases/population))*100 as PercentOfInfected
from coviddeaths_mysql_ready cmr 
-- where location like '%states%'
group by Location, Population
order by PercentOfInfected desc

-- Showing Countries with Highest Death Count per Population

select Location, MAX((total_deaths/Population)) * 100 as TotalDeathsByPop,
MAX(total_deaths) as TotalDeaths
from coviddeaths_mysql_ready cmr 
where continent is not null
group by Location
order by TotalDeaths desc


-- LET'S break things down by continent
select Continent, MAX(cast(total_deaths as signed)) as TotalDeaths
from coviddeaths_mysql_ready cmr 
where continent is not null
group by continent
order by TotalDeaths desc

-- showing continents with highest death count per population

select continent, max((total_deaths/population)) * 100 as deathbypop
from coviddeaths_mysql_ready cmr 
where continent is not null
group by continent
order by deathbypop desc


-- GLobal Numbers

select  SUM(new_cases), SUM(cast(new_deaths as signed)), sum(cast(new_deaths as signed))
/ SUM(new_cases) * 100 as deathPercentage
-- , total_deaths, (total_deaths/total_cases) * 100 as DeathPercentage
from coviddeaths_mysql_ready cmr 
where new_cases is not null
-- group by date
order by 1, 2

-- Looking at Total Population vs Vaccinations

select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(cast(vac.new_vaccinations as signed)) over (partition by dea.location order by dea.location,
dea.date) as RollingPeopleVaccinated -- , (RollingPeopleVaccinated/population) * 100
from coviddeaths_mysql_ready dea
join covidvaccinations_cleaned vac
	on dea.location = vac.location
	and dea.date = vac.date
where vac.new_vaccinations   is not null
order by 2, 3





with PopvsVac (Continent, location, date, Population, New_Vaccinations, RollingPeopleVaccinated)
as (
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(cast(vac.new_vaccinations as signed)) over (partition by dea.location order by dea.location,
dea.date) as RollingPeopleVaccinated -- , (RollingPeopleVaccinated/population) * 100
from coviddeaths_mysql_ready dea
join covidvaccinations_cleaned vac
	on dea.location = vac.location
	and dea.date = vac.date
where vac.new_vaccinations   is not null
 -- order by 2, 3
)
select *, (RollingPeopleVaccinated/Population)* 100
from PopvsVac




-- Temp Table
DROP TEMPORARY TABLE IF EXISTS PercentPopulationVaccinated;

CREATE TEMPORARY TABLE PercentPopulationVaccinated (
	Continent VARCHAR(255),
	Location VARCHAR(255),
	Date DATETIME,
	Population NUMERIC,
	New_vaccinations NUMERIC,
	RollingPeopleVaccinated NUMERIC
);

INSERT INTO PercentPopulationVaccinated
SELECT 
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	SUM(CAST(vac.new_vaccinations AS SIGNED)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM coviddeaths_mysql_ready dea
JOIN covidvaccinations_cleaned vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE vac.new_vaccinations IS NOT NULL;

SELECT *, (RollingPeopleVaccinated/Population) * 100 AS PercentVaccinated
FROM PercentPopulationVaccinated;


-- Creating View to store data for later visualization
DROP VIEW IF EXISTS PercentPopulationVaccinated;

CREATE OR REPLACE VIEW PercentPopulationVaccinated AS 
SELECT 
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	SUM(CAST(vac.new_vaccinations AS SIGNED)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM sys.coviddeaths_mysql_ready dea
JOIN sys.covidvaccinations_cleaned vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE vac.continent IS NOT NULL;


select * 
from PercentPopulationVaccinated;