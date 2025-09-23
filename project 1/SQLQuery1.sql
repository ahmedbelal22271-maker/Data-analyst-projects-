
select *
from PortfolioProject..CovidDeaths
order by 3,4

--Looking at Total Cases vs Total Deaths
--basically the percentage of you dying if you caught covid 

select Location, date ,total_cases, new_cases, total_deaths, (total_deaths/total_cases)*100 AS DeathPercentage
from PortfolioProject..CovidDeaths
where location like 'egypt'
order by 1,2;


select Location, 
	date, 
	population,
	total_cases,
	total_deaths,
	(total_cases/population)*100 AS InfectionRate
from PortfolioProject..CovidDeaths
where location like 'egypt'
order by 1,2;


--determining which country has the highest infection count.
--surprisingly the countries with the lowest populations are the one with the
--highest rates of infection

select 
	Location, 
	population,
	MAX(total_cases) AS HighestInfectionCount,
	Max((total_cases/population)*100) AS PopulationInfectionPercent
from PortfolioProject..CovidDeaths
group by Location, Population
order by PopulationInfectionPercent desc;


--showing the countries with the highest death percentage per populations

select
	Location,
	population,
	Max((total_deaths/population)*100) as DeathPerPopulation
from PortfolioProject..CovidDeaths
group by Location,population
order by DeathPerPopulation Desc;

--showing the countries with the max death counts

select
	Location,
	Max(cast(total_deaths as int)) as death_count
from PortfolioProject..CovidDeaths
where continent is not null
group by Location
order by death_count Desc;


--now we will analyze the numbers but for continent
--we will sort them by death_count

select
	continent,
	max(total_cases) as MaxTotalCases,
	Max(cast(total_deaths as int)) as death_count
from PortfolioProject..CovidDeaths
where continent is not null
group by continent
order by death_count desc;

-- showing the continents with the highest death
-- count per population

select
	continent,
	max(total_cases) as MaxTotalCases,
	Max(total_deaths / population) * 100 as DeathPercentage
from PortfolioProject..CovidDeaths
where continent is not null
group by continent
order by DeathPercentage desc;

-- global numbers
-- TotalCasesSum: the sum of all of the cases at that date across the world
-- TotalDeathSum: the sum of all of the deaths at that date across the world
-- TotalDeathPercentage: the percentage of dying at that date across the world

select
	date,
	sum(new_cases) as TotalCasesSum,
	sum(cast(new_deaths as int)) as TotalDeathsSum,
	(sum(cast(new_deaths as int)) / sum(new_cases))*100 as TotalDeathPercentage
from PortfolioProject..CovidDeaths
where continent is not null
group by date
order by 1,2 Desc;



-- looking at total population vs vaccination

select 
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	sum(cast(vac.new_vaccinations as bigint)) OVER(Partition by dea.location order by dea.location,
	dea.date)as RollingPeopleVaccinated
from PortfolioProject..CovidDeaths as dea
join PortfolioProject..CovidVaccinations as vac
	On dea.location = vac.location
	And dea.date = vac.date
where dea.continent is not null
	and population is not null
order by 2,3;


With PopvsVac (Continent, Location, Date, Population,New_Vaccinations, RollingPeopleVaccinated)
as(
select 
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	sum(cast(vac.new_vaccinations as bigint)) OVER(Partition by dea.location order by dea.location,
	dea.date)as RollingPeopleVaccinated
from PortfolioProject..CovidDeaths as dea
join PortfolioProject..CovidVaccinations as vac
	On dea.location = vac.location
	And dea.date = vac.date
where dea.continent is not null
	and population is not null
)

select *, (RollingPeopleVaccinated/Population)*100 as PercentageVaccinated
from PopvsVac


-- Temp table
-- 1. Drop temp if exists
DROP TABLE if exists #PercentPopulationVaccinated;
GO

-- 2. Create temp
CREATE TABLE #PercentPopulationVaccinated 
( 
    Continent NVARCHAR(255), 
    Location NVARCHAR(255), 
    Date DATETIME, 
    Population NUMERIC(18,2), 
    New_Vaccinations NUMERIC(18,2), 
    RollingPeopleVaccinated NUMERIC(18,2) 
);
GO

-- 3. Insert data
INSERT INTO #PercentPopulationVaccinated 
(Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated) 
SELECT  
    dea.continent, 
    dea.location, 
    dea.date, 
    dea.population, 
    vac.new_vaccinations, 
    SUM(CAST(vac.new_vaccinations AS BIGINT))  
        OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated 
FROM PortfolioProject..CovidDeaths AS dea 
JOIN PortfolioProject..CovidVaccinations AS vac 
    ON dea.location = vac.location 
   AND dea.date = vac.date 
WHERE dea.continent IS NOT NULL 
  AND dea.population IS NOT NULL;
GO

-- 4. Select
SELECT 
    *, 
    (RollingPeopleVaccinated / NULLIF(Population,0)) * 100 AS PercentageVaccinated 
FROM #PercentPopulationVaccinated;



USE PortfolioProject;
GO

drop view if exists PercentPopulationVaccinated
GO

create view PercentPopulationVaccinated as
SELECT  
    dea.continent, 
    dea.location, 
    dea.date, 
    dea.population, 
    vac.new_vaccinations, 
    SUM(CAST(vac.new_vaccinations AS BIGINT))  
        OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated 
FROM PortfolioProject..CovidDeaths AS dea 
JOIN PortfolioProject..CovidVaccinations AS vac 
    ON dea.location = vac.location 
   AND dea.date = vac.date 
WHERE dea.continent IS NOT NULL 
  AND dea.population IS NOT NULL;