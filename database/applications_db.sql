SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';


CREATE TABLE public.applications (
    id uuid NOT NULL,
    pet_id integer NOT NULL,
    applicant_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    age integer NOT NULL,
    has_home boolean NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
)
PARTITION BY HASH (id);


SET default_table_access_method = heap;


CREATE TABLE public.applications_old (
    id uuid NOT NULL,
    pet_id integer NOT NULL,
    applicant_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    age integer NOT NULL,
    has_home boolean NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE public.applications_p0 (
    id uuid NOT NULL,
    pet_id integer NOT NULL,
    applicant_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    age integer NOT NULL,
    has_home boolean NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE public.applications_p1 (
    id uuid NOT NULL,
    pet_id integer NOT NULL,
    applicant_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    age integer NOT NULL,
    has_home boolean NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE public.applications_p2 (
    id uuid NOT NULL,
    pet_id integer NOT NULL,
    applicant_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    age integer NOT NULL,
    has_home boolean NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE public.applications_p3 (
    id uuid NOT NULL,
    pet_id integer NOT NULL,
    applicant_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    age integer NOT NULL,
    has_home boolean NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE ONLY public.applications ATTACH PARTITION public.applications_p0 FOR VALUES WITH (modulus 4, remainder 0);


ALTER TABLE ONLY public.applications ATTACH PARTITION public.applications_p1 FOR VALUES WITH (modulus 4, remainder 1);



ALTER TABLE ONLY public.applications ATTACH PARTITION public.applications_p2 FOR VALUES WITH (modulus 4, remainder 2);


ALTER TABLE ONLY public.applications ATTACH PARTITION public.applications_p3 FOR VALUES WITH (modulus 4, remainder 3);



ALTER TABLE ONLY public.applications
    ADD CONSTRAINT applications_pkey1 PRIMARY KEY (id);


ALTER TABLE ONLY public.applications_p0
    ADD CONSTRAINT applications_p0_pkey PRIMARY KEY (id);



ALTER TABLE ONLY public.applications_p1
    ADD CONSTRAINT applications_p1_pkey PRIMARY KEY (id);



ALTER TABLE ONLY public.applications_p2
    ADD CONSTRAINT applications_p2_pkey PRIMARY KEY (id);


ALTER TABLE ONLY public.applications_p3
    ADD CONSTRAINT applications_p3_pkey PRIMARY KEY (id);



ALTER TABLE ONLY public.applications_old
    ADD CONSTRAINT applications_pkey PRIMARY KEY (id);



CREATE INDEX idx_applications_status ON ONLY public.applications USING btree (status);



CREATE INDEX applications_p0_status_idx ON public.applications_p0 USING btree (status);



CREATE INDEX applications_p1_status_idx ON public.applications_p1 USING btree (status);



CREATE INDEX applications_p2_status_idx ON public.applications_p2 USING btree (status);



CREATE INDEX applications_p3_status_idx ON public.applications_p3 USING btree (status);



ALTER INDEX public.applications_pkey1 ATTACH PARTITION public.applications_p0_pkey;



ALTER INDEX public.idx_applications_status ATTACH PARTITION public.applications_p0_status_idx;



ALTER INDEX public.applications_pkey1 ATTACH PARTITION public.applications_p1_pkey;



ALTER INDEX public.idx_applications_status ATTACH PARTITION public.applications_p1_status_idx;



ALTER INDEX public.applications_pkey1 ATTACH PARTITION public.applications_p2_pkey;

ALTER INDEX public.idx_applications_status ATTACH PARTITION public.applications_p2_status_idx;



ALTER INDEX public.applications_pkey1 ATTACH PARTITION public.applications_p3_pkey;


ALTER INDEX public.idx_applications_status ATTACH PARTITION public.applications_p3_status_idx;


