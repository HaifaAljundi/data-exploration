
-- Select data that we are going to use for analysis

SELECT Location, date, total_cases, new_cases, total_deaths, population
FROM PortfolioProject..CovidDeaths
Where continent is NOT NULL
ORDER BY 1, 2;

-- lookinf at Total Cases vs Total Deaths
-- shows likeilihood of death if you contract the virus
SELECT Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS DearhthPercentage
FROM PortfolioProject..CovidDeaths
where location like '%Emirates%'
AND continent is NOT NULL
ORDER BY 1, 2;

-- looking T Total cases vs population
-- shows what percentage of the population has contracted the virus
SELECT Location, date, population, total_cases, (total_cases/population)*100 AS PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
where location like '%Emirates%'
and continent is NOT NULL
ORDER BY 1, 2;

-- Looking at countries with the highest Infection rates compared to population
SELECT Location, population, Max(total_cases) AS MaxTotalCases, MAX((total_cases/population)*100) AS PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
-- where location like '%Emirates%'
Group by Location, population
ORDER BY PercentPopulationInfected DESC;

-- showing Countries with Highest Death Rates per population
SELECT Location, Max(total_deaths) AS MaxTotalDeaths
FROM PortfolioProject..CovidDeaths
-- where location like '%Emirates%'
Where continent is NOT NULL
Group by Location
ORDER BY MaxTotalDeaths DESC;

-- LET'S BREAK IT DOWN BY CONTINENT


-- showing the contineq with the highest death rates per population

SELECT continent, Max(total_deaths) AS MaxTotalDeaths
FROM PortfolioProject..CovidDeaths
-- where location like '%Emirates%'
Where continent is NOT NULL
Group by continent
ORDER BY MaxTotalDeaths DESC;
 
 -- Global Numbers
SELECT SUM(new_cases) as total_cases, SUM(new_deaths) as total_deaths, SUM(new_deaths)/SUM(new_cases)*100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
--where location like '%Emirates%'
WHERE continent is NOT NULL
-- Group by date
ORDER BY 1, 2;

-- looking at total population vs vaccinations

SELECT dea.continent, dea.Location, dea.date, dea.population, vac.new_vaccinations,
SUM (CONVERT(INT, vac.new_vaccinations)) OVER (PARTITION BY dea.Location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
-- ,(RollingPeopleVaccinated/dea.population)*100 AS PercentPopulationVaccinated
FROM PortfolioProject..CovidDeaths dea
Join PortfolioProject..CovidVaccinations vac
on dea.Location = vac.Location
and dea.date = vac.date
WHERE dea.continent is NOT NULL
ORDER BY 2,3



-- USE CTE

with PopvsVac (continent, Location, date, population, new_vaccinations, RollingPeopleVaccinated) as
(

SELECT dea.continent, dea.Location, dea.date, dea.population, vac.new_vaccinations,
SUM (vac.new_vaccinations) OVER (PARTITION BY dea.Location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths dea
Join PortfolioProject..CovidVaccinations vac
on dea.Location = vac.Location
and dea.date = vac.date
WHERE dea.continent is NOT NULL
)
Select *, (RollingPeopleVaccinated/population)*100 AS PercentPopulationVaccinated from PopvsVac
order by 2, 3

-- TEMP TABLE
Go
Drop TABLE if exists #PercentPopulationVaccinated
Go
Create Table #PercentPopulationVaccinated
(
    continent NVARCHAR(50),
    Location NVARCHAR(100),
    date DATE,
    population BIGINT,
    new_vaccinations BIGINT,
    RollingPeopleVaccinated BIGINT
) 
Insert into #PercentPopulationVaccinated
SELECT dea.continent, dea.Location, dea.date, dea.population, vac.new_vaccinations,
SUM (vac.new_vaccinations) OVER (PARTITION BY dea.Location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths dea
Join PortfolioProject..CovidVaccinations vac
on dea.Location = vac.Location
and dea.date = vac.date
--WHERE dea.continent is NOT NULL

Select *, (RollingPeopleVaccinated/population)*100 AS PercentPopulationVaccinated from #PercentPopulationVaccinated
order by 2, 3

-- Creating view to store data for later visualizations
GO
USE PortfolioProject;
GO

CREATE VIEW PercentPopulationVaccinated AS
SELECT dea.continent, dea.Location, dea.date, dea.population, vac.new_vaccinations,
SUM (vac.new_vaccinations) OVER (PARTITION BY dea.Location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
    ON dea.Location = vac.Location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;
GO

SELECT * FROM PercentPopulationVaccinated;