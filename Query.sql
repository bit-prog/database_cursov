create table airline.post(
    id_post  int generated always as identity ,
    name_post varchar not null unique ,
    primary key (id_post)
);

create table airline.crew(
    id_crew int generated always as identity,
    name_crew varchar not null unique ,
    primary key (id_crew)
);





create table airline.service(
    id_service int generated always as identity,
    name_service varchar not null unique ,
    primary key (id_service)
);




create table airline.airports(
    id_airport int generated always as identity primary key,
    name varchar not null,
    city varchar not null,
    airport_code varchar(5) not null unique,
    inn bigint not null check (inn > 0),
    address text not null
);

create table airline.aircraft(
    id_airports int not null,
    id_aircraft serial ,
    name_aircraft varchar not null,
    PRIMARY KEY (id_airports, id_aircraft),
    foreign key (id_airports) references airline.airports(id_airport) on delete cascade ,
    unique (id_airports,name_aircraft)
);

create table airline.person(
    id_airport int not null,
    inn_people bigint not null,
    full_name varchar not null,
    id_post int not null,
    id_crew int not null,
    id_service int not null,
    primary key (inn_people),
    foreign key (id_post) references airline.post(id_post) ,
    foreign key (id_crew) references  airline.crew(id_crew),
    foreign key (id_service) references airline.service(id_service),
    foreign key (id_airport) references airline.airports(id_airport) on delete cascade ,
    check(inn_people>0)
);

create table airline.route(
    id_route int generated always as identity,
    start_id_airport int not null,
    end_id_airport int not null,
    number_of_flight_hours interval not null check (number_of_flight_hours > '0 hours'),
    id_airport_aircraft int not null,
    id_aircrafts int not null,
    departure_time timestamp not null default now(),

    CHECK (start_id_airport <> end_id_airport),
    primary key (id_route),
    foreign key (start_id_airport) references airline.airports(id_airport) on delete cascade ,
    foreign key (end_id_airport) references airline.airports(id_airport) on delete cascade,
    foreign key (id_airport_aircraft  ,id_aircrafts) references airline.aircraft(id_airports,id_aircraft)
);

create table airline.tranzite(
    id_route int not null,
    number_parking varchar not null,
    id_airport_parking int not null,
    arrival_time interval not null,
    foreign key (id_route) references airline.route(id_route) on delete cascade ,
    foreign key (id_airport_parking) references airline.airports(id_airport)

);

CREATE INDEX idx_route_start_end
ON airline.route(start_id_airport, end_id_airport);

CREATE INDEX idx_route_departure
ON airline.route(departure_time);

CREATE INDEX idx_person_airport
ON airline.person(id_airport);

CREATE INDEX idx_airport_city
ON airline.airports(city);

CREATE INDEX idx_tranzite_route
ON airline.tranzite(id_route);

create view  vw_person as select full_name,id_post,id_crew,id_service from airline.person;

create view vw_routes_info as
select  r.id_route  ,
        a1.city as from_city,
        a2.city as to_city,
        r.departure_time,
        r.number_of_flight_hours
from airline.route r
join airline.airports a1 on r.start_id_airport=a1.id_airport
join airline.airports a2 on r.end_id_airport=a2.id_airport;

create view nw_popular_routes as
    select start_id_airport,count(*) from airline.route
group by start_id_airport having count(*)>1;


--разобрать
CREATE OR REPLACE FUNCTION update_routes_count()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE airline.airports
        SET routes_count = routes_count + 1
        WHERE id_airport = NEW.start_id_airport;

        RETURN NEW;
    END IF;

    IF TG_OP = 'DELETE' THEN
        UPDATE airline.airports
        SET routes_count = routes_count - 1
        WHERE id_airport = OLD.start_id_airport;

        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_route_count
AFTER INSERT OR DELETE
ON airline.route
FOR EACH ROW
EXECUTE FUNCTION update_routes_count();
--

