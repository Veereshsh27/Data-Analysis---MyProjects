--------------------Data cleaning-----------------------


--Continent column had null entries

delete 
from
coviddeaths
where continent is null
commit;

--------------------Data Analysis-----------------------

----Cases wrt population per location----------
select location,population,date,Totalcasesperlocation,
round(cast(totalcasesperlocation as bigint)*100/population,4) as percentagecases
from
(
select location,population,date,max(cast(total_cases as int)) as Totalcasesperlocation
from
CovidDeaths
 
--continent='asia'
group by location,population,date) as  a

order by 5 desc


-----Location which had zero cases------


select location,continent
from
(
select location,continent,sum(new_cases) as Totalcasespercontinent
from
CovidDeaths
group by location,continent
) as a1
where Totalcasespercontinent is null
order by continent


-----------Rate of deaths wrt cases per country-------------
select location,population,
totalcases,totaldeaths,
deathratewrtcases
from
(
select 
location,
continent,
population,
max(total_cases) as totalcases,
sum(cast(new_deaths as int)) as totaldeaths,
round(sum(cast(new_deaths as int))*100/max(total_cases),4) as deathratewrtcases
from
coviddeaths
group by location,continent,population) as a1
--where deathrate is not null
order by 5 desc

--Vanuatu has the highest death rate with 25 deaths per 100 cases while,Singapore had lowest death rate--

-------------Countries with cases but no deaths--------------------- 

select location
from
(
select location,round(sum(cast(new_deaths as int))*100/
sum(new_cases),2) as deathrate
from
coviddeaths
group by location) as a1
where deathrate is null


-----------------Total cases vs population %------------------
select location,population,round(max(cast(total_cases as bigint))*100/population,4) as total
from coviddeaths
group by location,population
order by total desc

------------Total deaths vs population ------------------------

select location,population,sum(cast(new_deaths as int)) as totaldeaths
from
coviddeaths
group by location,population
order by totaldeaths desc

--USA had the highest numnber of deaths and Grenada with the lowest deaths

-------------------Location wise monthly change in difference of ICU Patients admitted------------------------ 

select location,month,year,totalicupatientsforthemonth,
lag(totalicupatientsforthemonth) over (partition by location order by year,month) as previousentry,
totalicupatientsforthemonth-lag(totalicupatientsforthemonth) over (partition by location order by year,month) as MoMdifference
from
(
select location,month(date) as month,year(date) as year,
max(cast(icu_patients as int)) as totalicupatientsforthemonth
from
coviddeaths
where icu_patients is not null
--where location='canada'
group by location,month(date),year(date)) as a1
order by location,year,month;

---------------------------------------------------------------
------------Data cleaning of vaccinations table---------------
delete 
from
Vaccinations
where continent is null
commit;

-----------location wise YoY,MoM Total tests vs population ----------------

select location,population,maxtests,round(maxtests/population,4) as percentagetestswrtpopulation
from
(
select v.location,cd.population,max(cast(v.total_tests as int)) as Maxtests
from
vaccinations v
left join coviddeaths cd on v.date=cd.date
where v.location=cd.location 
--v.location='timor'
group by v.location,cd.population
) as a
order by 3 desc


--Slovakia had the highest percentage of tests conducted wrt population, while Madagascar has the lowest percentage of tests conducted-- 

-----------------Percentage Vaccinated vs population---------------------------


select location,population,totalvaccinations,
cast(totalvaccinations as bigint)*100/population as percentagevaccinated
from
(
select v.location,cd.population,max(cast(v.people_vaccinated as int)) as totalvaccinations--,people_vaccinated,people_fully_vaccinated,new_vaccinations
from
vaccinations v
left join coviddeaths cd on v.date=cd.date 
where v.location=cd.location
--where location='india'
group by v.location,cd.population) as a
order by 4 desc

--Gibraltor shows more people_vaccinated than it's population and it can due various reasons--
--1. Inaccurate data set, population not taken into account correctly can be one reason
--2.Many people cross Gibraltor form Spain to work, other reason could be people apart from residents being vaccinated

--In total, Gibraltor vaccinated wider group of people then just residents------

--Falkland Islands next shows the highest number of people vaccinated wrt population--
--Cameroon had the lowest percentage of vaccinated people--

--People_vaccinated data is missing for locations with null entries--

---------------------------------------------------------------------------------





































































































