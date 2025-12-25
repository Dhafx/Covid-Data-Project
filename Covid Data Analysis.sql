-- Select *
-- from CovidProject ..CovidDeaths

--Select *
--from CovidProject ..CovidVaccinations

Select Location, date, total_cases, new_cases, total_deaths, population
from CovidProject..CovidDeaths
order by 1,2


-- Total Cases vs Total Deaths
Select Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from CovidProject..CovidDeaths
where location = 'Indonesia' and (total_deaths/total_cases)*100 >= 9
order by 1,2

-- Total Cases vs Population Indonesia
Select Location, date, total_cases, population, (total_cases/population)*100 as CasesPercentage
from CovidProject..CovidDeaths
where location = 'Indonesia'
order by 1,2

-- Total Cases vs Population 
Select Location, population, MAX(total_cases) as HighestTotalCase, MAX((total_cases/population)*100) as CasesPercentage
from CovidProject..CovidDeaths
--where location = 'Indonesia'
group by location, population
order by CasesPercentage desc

-- Country with the highest death count per population
Select Location, population, MAX(cast(total_deaths as int)) as HighestDeath, MAX((total_deaths/population)*100) as DeathPercentage
from CovidProject..CovidDeaths
--where location = 'Indonesia'
where continent is not null
group by location, population
order by HighestDeath desc

-- Group by Continent
Select continent, MAX(cast(total_deaths as int)) as HighestDeath, MAX((total_deaths/population)*100) as DeathPercentage
from CovidProject..CovidDeaths
--where location = 'Indonesia'
where continent is not null
group by continent
order by HighestDeath desc

--Global Numbers
Select date, sum(new_cases) as total_cases, sum(cast(new_deaths as int)) as total_deaths, sum(cast(new_deaths as int))/sum(new_cases)*100 as death_percentage
from CovidProject..CovidDeaths
where continent is not null
group by date
order by 1,2

Select sum(new_cases) as total_cases, sum(cast(new_deaths as int)) as total_deaths, sum(cast(new_deaths as int))/sum(new_cases)*100 as death_percentage
from CovidProject..CovidDeaths
where continent is not null
--group by date
order by 1,2

-- Total population vs Vaccinations
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location, dea.date)
from CovidProject..CovidDeaths dea
join CovidProject ..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
order by 2,3

-- Temp Table
drop table if exists #VaccinatedPercentage
create table #VaccinatedPercentage
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingPeopleVacc numeric
)

insert into #VaccinatedPercentage
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location, dea.date) as RollingPeopleVacc
from CovidProject..CovidDeaths dea
join CovidProject ..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
--where dea.continent is not null
--order by 2,3

select *, (RollingPeopleVacc/population)*100 as VaccPercentation
from #VaccinatedPercentage


-- Creating View for Visualitation
Create view GlobalNumbers as
Select date, sum(new_cases) as total_cases, sum(cast(new_deaths as int)) as total_deaths, sum(cast(new_deaths as int))/sum(new_cases)*100 as death_percentage
from CovidProject..CovidDeaths
where continent is not null
group by date

Create view VaccinatedPercentage as
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location, dea.date) as RollingPeopleVacc
from CovidProject..CovidDeaths dea
join CovidProject ..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date

SELECT *,
       (RollingPeopleVacc / population) * 100 AS VaccPercentage
FROM VaccinatedPercentage
ORDER BY location, date;