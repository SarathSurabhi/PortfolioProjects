--Covid 19 Dataset exploration

SELECT * 
FROM Portfolio_Project..CovidDeaths
where continent is not null
order by location,date

--Exploring the data that's going to start with

SELECT Location, date, total_cases, new_cases, total_deaths, population
from Portfolio_Project..CovidDeaths
order by 1,2

--Looking at Total cases vs Total Deaths (percentage of Deaths if you contact COVID) 

SELECT Location, date, total_cases, total_deaths, (total_deaths/total_cases) *100 as PercentofDeath
from Portfolio_Project..CovidDeaths
where location like '%states%'
order by 1,2

--Total Cases vs Population (Percentage of population affected)

SELECT Location, date, population, total_cases, (total_cases/population) *100 as InfectedPopulationPercent
from Portfolio_Project..CovidDeaths
order by 1,2

--Countries with high percent infected population

SELECT location, population, MAX(total_cases) as Highest_Infected_Count, MAX((total_cases/population)) *100 as Infected_Population_percent
from Portfolio_Project..CovidDeaths
group by location, population
order by Infected_Population_percent desc
 
 --Countries with high death count per population

SELECT location, MAX(population) as Total_population, MAX(cast(total_deaths as int)) as Total_Countof_Death
from Portfolio_Project..CovidDeaths
where continent is not null
group by location
order by Total_Countof_Death desc

--Breaking down by Continent

--Continents with highest death rate

SELECT continent, max(cast(total_deaths as int)) as Total_Death_Count
from Portfolio_Project..CovidDeaths
where continent is not null
group by continent
order by Total_Death_Count desc

--Global Numbers

SELECT sum(new_cases) as Total_cases, sum(CAST(new_deaths as int)) as Total_deaths, sum(CAST(new_deaths as int))/sum(new_cases) *100 as Death_percent
from Portfolio_Project..CovidDeaths
where continent is not null
order by 1,2


--Total Population vs population vaccinated

SELECT *
from Portfolio_Project..CovidDeaths dea
join Portfolio_Project..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
--
Select dea.continent, dea.location,dea.date,dea.population, vac.new_vaccinations
from Portfolio_Project..CovidDeaths dea
join Portfolio_Project..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
order by 2,3


Select dea.continent, dea.location,dea.date,dea.population, vac.new_vaccinations,
sum(convert(int, vac.new_vaccinations)) over (partition by dea.location order by dea.location, dea.date)
from Portfolio_Project..CovidDeaths dea
join Portfolio_Project..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
order by 2,3

--creating a CTE 

with PopvVac (Continent, Location, Date, Population, Nwe_Vaccinations, RollCount_People_Vaccinated)
as
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(convert(int, vac.new_vaccinations)) over (partition by dea.location order by dea.location, dea.date) as RollCount_People_Vaccinated
from Portfolio_Project..CovidDeaths dea
join Portfolio_Project..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
)
Select *, (RollCount_People_Vaccinated/population) *100
from PopvVac

--Using table to perform calculation on partitions

Drop table if exists #VaccinatedrateofPopulation
Create table #VaccinatedrateofPopulation
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
new_vaccinations numeric,
RollCount_People_Vaccinated numeric
)

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(convert(int, vac.new_vaccinations)) over (partition by dea.location order by dea.location, dea.date) as RollCount_People_Vaccinated
from Portfolio_Project..CovidDeaths dea
join Portfolio_Project..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
Select *, (RollCount_People_Vaccinated/population) *100
from #VaccinatedrateofPopulation


--Creating View

Create view VaccinatedateofPopulation as
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(convert(int, vac.new_vaccinations)) over (partition by dea.location order by dea.location, dea.date) as RollCount_People_Vaccinated
from Portfolio_Project..CovidDeaths dea
join Portfolio_Project..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null