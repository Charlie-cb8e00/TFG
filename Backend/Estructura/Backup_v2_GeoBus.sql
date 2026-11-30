--
-- PostgreSQL database dump
--

\restrict zlFQptpza84cOlTQlrpeRmzNe6kqgyRaLDpbOSRlCgZy45ObHiPxHeZpYqohs3w

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-11-30 13:06:50

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 2 (class 3079 OID 16873)
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- TOC entry 5046 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 225 (class 1259 OID 16766)
-- Name: autobus; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.autobus (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL
);


--
-- TOC entry 224 (class 1259 OID 16765)
-- Name: autobus_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.autobus ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.autobus_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 233 (class 1259 OID 16843)
-- Name: aviso; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.aviso (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    tiempo smallint NOT NULL,
    usuario_id integer NOT NULL,
    parada_id integer NOT NULL,
    CONSTRAINT aviso_tiempo_check CHECK (((tiempo >= 1) AND (tiempo <= 120)))
);


--
-- TOC entry 232 (class 1259 OID 16842)
-- Name: aviso_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.aviso ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.aviso_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 221 (class 1259 OID 16740)
-- Name: linea; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.linea (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL
);


--
-- TOC entry 226 (class 1259 OID 16773)
-- Name: linea_autobus; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.linea_autobus (
    linea_id integer NOT NULL,
    autobus_id integer NOT NULL
);


--
-- TOC entry 220 (class 1259 OID 16739)
-- Name: linea_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.linea ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.linea_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 223 (class 1259 OID 16748)
-- Name: parada; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.parada (
    id integer NOT NULL,
    nombre character varying(150) NOT NULL,
    latitud numeric(9,6) NOT NULL,
    longitud numeric(9,6) NOT NULL,
    codigo_ctmas integer,
    CONSTRAINT parada_latitud_check CHECK (((latitud >= ('-90'::integer)::numeric) AND (latitud <= (90)::numeric))),
    CONSTRAINT parada_longitud_check CHECK (((longitud >= ('-180'::integer)::numeric) AND (longitud <= (180)::numeric)))
);


--
-- TOC entry 234 (class 1259 OID 16912)
-- Name: parada_linea; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.parada_linea (
    parada_id integer NOT NULL,
    linea_id integer NOT NULL
);


--
-- TOC entry 235 (class 1259 OID 16929)
-- Name: linea_parada; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.linea_parada AS
 SELECT p.nombre AS parada,
    l.nombre AS linea
   FROM ((public.parada_linea pl
     JOIN public.parada p ON ((p.id = pl.parada_id)))
     JOIN public.linea l ON ((l.id = pl.linea_id)));


--
-- TOC entry 231 (class 1259 OID 16824)
-- Name: monedero; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.monedero (
    id integer NOT NULL,
    nombre character varying(50) NOT NULL,
    tipo_tarjeta character varying(20) NOT NULL,
    saldo numeric(10,2) DEFAULT 0 NOT NULL,
    usuario_id integer NOT NULL,
    CONSTRAINT monedero_saldo_check CHECK ((saldo >= (0)::numeric)),
    CONSTRAINT monedero_tipo_tarjeta_check CHECK (((tipo_tarjeta)::text = ANY ((ARRAY['bancaria'::character varying, 'credito'::character varying, 'estudiante'::character varying, 'transporte'::character varying])::text[])))
);


--
-- TOC entry 230 (class 1259 OID 16823)
-- Name: monedero_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.monedero ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.monedero_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 222 (class 1259 OID 16747)
-- Name: parada_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.parada ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.parada_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 228 (class 1259 OID 16791)
-- Name: usuario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    correo character varying(150) NOT NULL,
    contrasena character varying(255) NOT NULL
);


--
-- TOC entry 227 (class 1259 OID 16790)
-- Name: usuario_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.usuario ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.usuario_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 229 (class 1259 OID 16804)
-- Name: usuario_parada; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario_parada (
    usuario_id integer NOT NULL,
    parada_id integer NOT NULL,
    favorito boolean DEFAULT true NOT NULL
);


--
-- TOC entry 5031 (class 0 OID 16766)
-- Dependencies: 225
-- Data for Name: autobus; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.autobus (id, nombre) OVERRIDING SYSTEM VALUE VALUES (1, 'M-104');
INSERT INTO public.autobus (id, nombre) OVERRIDING SYSTEM VALUE VALUES (2, 'M-131');
INSERT INTO public.autobus (id, nombre) OVERRIDING SYSTEM VALUE VALUES (3, 'M-131 (Hospital Tomillar)');
INSERT INTO public.autobus (id, nombre) OVERRIDING SYSTEM VALUE VALUES (4, 'M-132');
INSERT INTO public.autobus (id, nombre) OVERRIDING SYSTEM VALUE VALUES (5, 'M-132B (Polígono La Isla)');
INSERT INTO public.autobus (id, nombre) OVERRIDING SYSTEM VALUE VALUES (6, 'M-132B (Crown y Copero)');
INSERT INTO public.autobus (id, nombre) OVERRIDING SYSTEM VALUE VALUES (7, 'M-133 (Echaguy)');
INSERT INTO public.autobus (id, nombre) OVERRIDING SYSTEM VALUE VALUES (8, 'M-133 (Olivar de Quintos)');
INSERT INTO public.autobus (id, nombre) OVERRIDING SYSTEM VALUE VALUES (9, 'M-134');
INSERT INTO public.autobus (id, nombre) OVERRIDING SYSTEM VALUE VALUES (10, 'M-134 (Directo A-4)');
INSERT INTO public.autobus (id, nombre) OVERRIDING SYSTEM VALUE VALUES (11, 'M-134 (Hospital Tomillar)');


--
-- TOC entry 5039 (class 0 OID 16843)
-- Dependencies: 233
-- Data for Name: aviso; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- TOC entry 5027 (class 0 OID 16740)
-- Dependencies: 221
-- Data for Name: linea; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.linea (id, nombre) OVERRIDING SYSTEM VALUE VALUES (1, 'M-104 - Alcalá de Guadaíra - Hospital de Valme');
INSERT INTO public.linea (id, nombre) OVERRIDING SYSTEM VALUE VALUES (2, 'M-131 - Dos Hermanas - Sevilla (Directo)');
INSERT INTO public.linea (id, nombre) OVERRIDING SYSTEM VALUE VALUES (3, 'M-131 - Dos Hermanas - Sevilla (por Hospital Tomillar)');
INSERT INTO public.linea (id, nombre) OVERRIDING SYSTEM VALUE VALUES (4, 'M-132 - Dos Hermanas - Sevilla');
INSERT INTO public.linea (id, nombre) OVERRIDING SYSTEM VALUE VALUES (5, 'M-132B - Dos Hermanas (por Polígono La Isla) - Fuente del Rey - Sevilla');
INSERT INTO public.linea (id, nombre) OVERRIDING SYSTEM VALUE VALUES (6, 'M-132B - Dos Hermanas (por Polígono La Isla, Crown y Copero) - Fuente del Rey - Sevilla');
INSERT INTO public.linea (id, nombre) OVERRIDING SYSTEM VALUE VALUES (7, 'M-133 - Dos Hermanas - Montequinto (por Echaguy) - Sevilla');
INSERT INTO public.linea (id, nombre) OVERRIDING SYSTEM VALUE VALUES (8, 'M-133 - Dos Hermanas (por Olivar de Quintos) - Sevilla');
INSERT INTO public.linea (id, nombre) OVERRIDING SYSTEM VALUE VALUES (9, 'M-134 - Los Palacios - Sevilla');
INSERT INTO public.linea (id, nombre) OVERRIDING SYSTEM VALUE VALUES (10, 'M-134 - Los Palacios - Sevilla (Directo por A-4)');
INSERT INTO public.linea (id, nombre) OVERRIDING SYSTEM VALUE VALUES (11, 'M-134 - Parcial Los Palacios - Hospital Tomillar');


--
-- TOC entry 5032 (class 0 OID 16773)
-- Dependencies: 226
-- Data for Name: linea_autobus; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.linea_autobus (linea_id, autobus_id) VALUES (1, 1);
INSERT INTO public.linea_autobus (linea_id, autobus_id) VALUES (2, 2);
INSERT INTO public.linea_autobus (linea_id, autobus_id) VALUES (3, 3);
INSERT INTO public.linea_autobus (linea_id, autobus_id) VALUES (4, 4);
INSERT INTO public.linea_autobus (linea_id, autobus_id) VALUES (5, 5);
INSERT INTO public.linea_autobus (linea_id, autobus_id) VALUES (6, 6);
INSERT INTO public.linea_autobus (linea_id, autobus_id) VALUES (7, 7);
INSERT INTO public.linea_autobus (linea_id, autobus_id) VALUES (8, 8);
INSERT INTO public.linea_autobus (linea_id, autobus_id) VALUES (9, 9);
INSERT INTO public.linea_autobus (linea_id, autobus_id) VALUES (10, 10);
INSERT INTO public.linea_autobus (linea_id, autobus_id) VALUES (11, 11);


--
-- TOC entry 5037 (class 0 OID 16824)
-- Dependencies: 231
-- Data for Name: monedero; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (6, 'Tarjeta bancaria', 'bancaria', 12.50, 4);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (7, 'Tarjeta de crédito', 'credito', 8.75, 4);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (8, 'Tarjeta estudiante', 'estudiante', 15.00, 5);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (9, 'Tarjeta transporte', 'transporte', 20.00, 5);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (10, 'Tarjeta bancaria', 'bancaria', 30.00, 6);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (11, 'Tarjeta transporte', 'transporte', 10.50, 7);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (12, 'Tarjeta estudiante', 'estudiante', 5.75, 8);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (13, 'Tarjeta bancaria', 'bancaria', 18.00, 4);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (14, 'Tarjeta de crédito', 'credito', 25.50, 4);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (15, 'Tarjeta estudiante', 'estudiante', 10.00, 5);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (16, 'Tarjeta transporte', 'transporte', 7.25, 5);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (17, 'Tarjeta bancaria', 'bancaria', 42.00, 6);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (18, 'Tarjeta de crédito', 'credito', 16.80, 6);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (19, 'Tarjeta transporte', 'transporte', 12.00, 7);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (20, 'Tarjeta bancaria', 'bancaria', 9.99, 7);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (21, 'Tarjeta estudiante', 'estudiante', 6.50, 8);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (22, 'Tarjeta transporte', 'transporte', 14.25, 8);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (23, 'Tarjeta bancaria', 'bancaria', 18.00, 4);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (24, 'Tarjeta bancaria', 'bancaria', 42.00, 5);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (25, 'Tarjeta bancaria', 'bancaria', 9.99, 6);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (26, 'Tarjeta bancaria', 'bancaria', 25.50, 7);
INSERT INTO public.monedero (id, nombre, tipo_tarjeta, saldo, usuario_id) OVERRIDING SYSTEM VALUE VALUES (27, 'Tarjeta bancaria', 'bancaria', 31.75, 8);


--
-- TOC entry 5029 (class 0 OID 16748)
-- Dependencies: 223
-- Data for Name: parada; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (1, 'AV CRISTOBAL COLON', 37.281143, -5.931440, 2456);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (2, 'AV CRISTOBAL COLON (CAMPING VILLSOM)', 37.279307, -5.934784, 3421);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (3, 'AV 4 DE DICIEMBRE (AV DOCTOR FLEMING) (IDA)', 37.282973, -5.938801, 3415);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (4, 'AV 4 DE DICIEMBRE (LA MOTILLA) (IDA)', 37.287220, -5.942535, 3413);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (5, 'ACEITES LA ESPANOLA', 37.299271, -5.957723, 2528);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (6, 'BDA LOS NARANJITOS BELLAVISTA', 37.316029, -5.968956, 3057);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (7, 'HOSPITAL DE VALME (IDA)', 37.318675, -5.968749, 3056);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (8, 'PENA SEVILLISTA BELLAVISTA (IDA)', 37.324182, -5.968397, 3066);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (9, 'ANTIGUA FABRICA DE URALITA', 37.334405, -5.969208, 3068);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (10, 'AV DE JEREZ FREMAP (IDA)', 37.344658, -5.974337, 3064);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (11, 'HOSPITAL VIGIL DE QUINONES', 37.346856, -5.975634, 3028);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (12, 'LOS BERMEJALES (IDA)', 37.351297, -5.976742, 3026);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (13, 'EST BENITO VILLAMARIN (IDA)', 37.357131, -5.980262, 2962);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (14, 'AV DE LA PALMERA HOSPITAL', 37.360538, -5.982437, 2958);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (15, 'AV DE LA PALMERA (BUENO MONREAL)', 37.367347, -5.986652, 3265);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (16, 'AV DE LA PALMERA FRENTE PABELLON GUATEMALA', 37.374219, -5.990729, 3005);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (17, 'AV DE PORTUGAL BAR CITROEN', 37.378880, -5.988153, 3021);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (18, 'AV DE LA BORBOLLA', 37.374484, -5.985366, 2953);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (19, 'M SIUROT', 37.367837, -5.985366, 2959);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (20, 'HOSPITAL VIRGEN DEL ROCIO MARQUES LUCA DE TENA', 37.360316, -5.981883, 2961);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (21, 'EST BENITO VILLAMARIN (VUELTA)', 37.356863, -5.980801, 2963);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (22, 'LOS BERMEJALES (VUELTA)', 37.351943, -5.977640, 3025);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (23, 'GRUPO PLANETA', 37.345873, -5.975458, 3027);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (24, 'AV DE JEREZ FREMAP (VUELTA)', 37.343449, -5.973969, 3012);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (25, 'OPEL AV DE JEREZ', 37.334482, -5.969605, 3030);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (26, 'PENA SEVILLISTA BELLAVISTA (VUELTA)', 37.324189, -5.968769, 3266);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (27, 'HOSPITAL DE VALME (VUELTA)', 37.318890, -5.969076, 3065);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (28, 'PGNO LA PALMERA', 37.307593, -5.969908, 2518);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (29, 'AV 4 DE DICIEMBRE (LA MOTILLA) (VUELTA)', 37.287177, -5.942610, 3414);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (30, 'AV 4 DE DICIEMBRE (AV DOCTOR FLEMING) (VUELTA)', 37.283020, -5.938930, 3416);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (31, 'CAMPING VILLSOM TRASERA', 37.276919, -5.937926, 2512);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (32, 'URB PARQUE GIRALDA', 37.269931, -5.936193, 2513);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (33, 'BDA LAS PORTADAS', 37.268070, -5.936179, 2514);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (34, 'AV 4 DE DICIEMBRE (BDA LAS TORRES)', 37.267736, -5.926780, 2476);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (35, 'AV 4 DE DICIEMBRE (BDA EL ROCIO)', 37.273083, -5.931087, 3419);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (36, 'BDA VIRGEN DEL ROCIO', 37.273901, -5.928507, 2472);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (37, 'BDA CIUDAD BLANCA', 37.271415, -5.926231, 2473);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (38, 'BDA MONTECILLOS', 37.274772, -5.920571, 2471);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (39, 'AV ANDALUCIA QUINTANO', 37.279585, -5.921416, 2470);
INSERT INTO public.parada (id, nombre, latitud, longitud, codigo_ctmas) VALUES (40, 'AV ANDALUCIA CONSULTORIO', 37.281922, -5.926042, 2469);


--
-- TOC entry 5040 (class 0 OID 16912)
-- Dependencies: 234
-- Data for Name: parada_linea; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (1, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (1, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (1, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (2, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (3, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (3, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (3, 11);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (4, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (4, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (4, 11);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (5, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (6, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (6, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (6, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (7, 1);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (7, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (7, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (7, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (7, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (8, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (8, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (8, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (9, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (9, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (9, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (9, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (9, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (9, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (10, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (10, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (10, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (10, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (10, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (10, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (10, 11);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (11, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (11, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (11, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (11, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (11, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (11, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (11, 11);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (12, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (12, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (12, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (12, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (12, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (12, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (12, 10);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (13, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (13, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (13, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (13, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (13, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (13, 7);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (13, 8);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (13, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (13, 10);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (14, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (14, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (14, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (14, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (14, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (14, 7);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (14, 8);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (14, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (14, 10);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (15, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (15, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (15, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (15, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (15, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (15, 7);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (15, 8);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (15, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (15, 10);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (16, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (16, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (16, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (16, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (16, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (16, 7);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (16, 8);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (16, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (16, 10);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (17, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (17, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (17, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (17, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (17, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (17, 7);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (17, 8);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (17, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (17, 10);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (18, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (18, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (18, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (18, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (18, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (18, 7);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (18, 8);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (18, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (18, 10);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (19, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (19, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (19, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (19, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (19, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (19, 7);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (19, 8);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (19, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (19, 10);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (19, 11);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (20, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (20, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (20, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (20, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (20, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (20, 7);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (20, 8);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (20, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (20, 10);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (20, 11);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (21, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (21, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (21, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (21, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (21, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (21, 7);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (21, 8);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (21, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (21, 10);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (21, 11);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (22, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (22, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (22, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (22, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (22, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (22, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (22, 10);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (23, 1);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (23, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (23, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (23, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (23, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (24, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (24, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (24, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (25, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (25, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (25, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (25, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (25, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (25, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (26, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (26, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (26, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (26, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (26, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (26, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (27, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (27, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (27, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (27, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (27, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (27, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (28, 2);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (28, 3);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (28, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (28, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (28, 6);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (28, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (29, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (29, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (29, 11);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (30, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (30, 9);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (30, 11);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (31, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (32, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (33, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (34, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (34, 10);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (35, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (35, 10);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (36, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (37, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (38, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (39, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (40, 4);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (40, 5);
INSERT INTO public.parada_linea (parada_id, linea_id) VALUES (40, 6);


--
-- TOC entry 5034 (class 0 OID 16791)
-- Dependencies: 228
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.usuario (id, nombre, correo, contrasena) OVERRIDING SYSTEM VALUE VALUES (4, 'Carlos Rodríguez', 'carlos.rodriguez@gmail.com', '$2a$06$MS7ol/FCPi9PH5A/zR.CAexq/d1.CENve32iCOfwDwQ09dGgxYw86');
INSERT INTO public.usuario (id, nombre, correo, contrasena) OVERRIDING SYSTEM VALUE VALUES (5, 'María Fernández', 'maria.fernandez@gmail.com', '$2a$06$lMzHYmzYPShHqq3BU.h.NuKjNqa94EHwRiR9McUf8orOqToNpL/Cq');
INSERT INTO public.usuario (id, nombre, correo, contrasena) OVERRIDING SYSTEM VALUE VALUES (6, 'Daniel García', 'daniel.garcia@gmail.com', '$2a$06$rPNwk0G9xfmdon6PX37Uz.8xZJ45B7MQgworAB87h8wW7VytOu6Ue');
INSERT INTO public.usuario (id, nombre, correo, contrasena) OVERRIDING SYSTEM VALUE VALUES (7, 'Laura Sánchez', 'laura.sanchez@gmail.com', '$2a$06$3Qrfzud0p6QnImEcy7x0k.Ij6ifmlvua4w4Q6WtIBCHRxexmvGqCC');
INSERT INTO public.usuario (id, nombre, correo, contrasena) OVERRIDING SYSTEM VALUE VALUES (8, 'Alejandro Martín', 'alejandro.martin@gmail.com', '$2a$06$axlQNOZY1cGhchCDJ/f5f.WmAswud..tUqe2w641NZZ3FYuKEG5.W');
INSERT INTO public.usuario (id, nombre, correo, contrasena) OVERRIDING SYSTEM VALUE VALUES (9, 'Carlos Beltran Howe', 'charliehowe575@gmail.com', '$2a$06$iiZNRFkzWUwPVGPpGou3ye.KtTDkHFTOXR7pUNrgSroY8EslA8IvG');
INSERT INTO public.usuario (id, nombre, correo, contrasena) OVERRIDING SYSTEM VALUE VALUES (10, 'Sergio Medina', 'smedcor0103@g.educaand.es', '$2a$06$aTAE.glV4RZvcVuuFVWH8ehactdIyGf.iIVdAfdyMK7/4pkCzpeai');
INSERT INTO public.usuario (id, nombre, correo, contrasena) OVERRIDING SYSTEM VALUE VALUES (11, 'Francisco Javier Rodriguez', 'frodpla916@g.educaand.es', '$2a$06$OH35DCMywkwTjH3FuljcOO4pJEivcvnCq27TzyW6sgC0vPI09xdIu');
INSERT INTO public.usuario (id, nombre, correo, contrasena) OVERRIDING SYSTEM VALUE VALUES (12, 'Marcos Hidalgo', 'mhidgar0410@g.educaand.es', '$2a$06$/kAAwj6WvEeLuRwkCM14g.00O2T9Z8evo7Wz7bVtJSZvaQBWmieNq');
INSERT INTO public.usuario (id, nombre, correo, contrasena) OVERRIDING SYSTEM VALUE VALUES (13, 'Israel Fernandez', 'israel1234@g.educaand.es', '$2a$06$9.T34xSa0rKMMjDujDNJ0.xgYBg1KgzC7uZBkTcRlAQBSfhY5Fy8C');


--
-- TOC entry 5035 (class 0 OID 16804)
-- Dependencies: 229
-- Data for Name: usuario_parada; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- TOC entry 5047 (class 0 OID 0)
-- Dependencies: 224
-- Name: autobus_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.autobus_id_seq', 11, true);


--
-- TOC entry 5048 (class 0 OID 0)
-- Dependencies: 232
-- Name: aviso_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.aviso_id_seq', 1, false);


--
-- TOC entry 5049 (class 0 OID 0)
-- Dependencies: 220
-- Name: linea_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.linea_id_seq', 11, true);


--
-- TOC entry 5050 (class 0 OID 0)
-- Dependencies: 230
-- Name: monedero_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.monedero_id_seq', 27, true);


--
-- TOC entry 5051 (class 0 OID 0)
-- Dependencies: 222
-- Name: parada_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.parada_id_seq', 40, true);


--
-- TOC entry 5052 (class 0 OID 0)
-- Dependencies: 227
-- Name: usuario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.usuario_id_seq', 13, true);


--
-- TOC entry 4847 (class 2606 OID 16772)
-- Name: autobus autobus_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.autobus
    ADD CONSTRAINT autobus_pkey PRIMARY KEY (id);


--
-- TOC entry 4862 (class 2606 OID 16853)
-- Name: aviso aviso_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aviso
    ADD CONSTRAINT aviso_pkey PRIMARY KEY (id);


--
-- TOC entry 4864 (class 2606 OID 16855)
-- Name: aviso aviso_usuario_id_parada_id_tiempo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aviso
    ADD CONSTRAINT aviso_usuario_id_parada_id_tiempo_key UNIQUE (usuario_id, parada_id, tiempo);


--
-- TOC entry 4850 (class 2606 OID 16779)
-- Name: linea_autobus linea_autobus_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.linea_autobus
    ADD CONSTRAINT linea_autobus_pkey PRIMARY KEY (linea_id, autobus_id);


--
-- TOC entry 4842 (class 2606 OID 16746)
-- Name: linea linea_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.linea
    ADD CONSTRAINT linea_pkey PRIMARY KEY (id);


--
-- TOC entry 4860 (class 2606 OID 16836)
-- Name: monedero monedero_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.monedero
    ADD CONSTRAINT monedero_pkey PRIMARY KEY (id);


--
-- TOC entry 4868 (class 2606 OID 16918)
-- Name: parada_linea parada_linea_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parada_linea
    ADD CONSTRAINT parada_linea_pkey PRIMARY KEY (parada_id, linea_id);


--
-- TOC entry 4844 (class 2606 OID 16759)
-- Name: parada parada_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parada
    ADD CONSTRAINT parada_pkey PRIMARY KEY (id);


--
-- TOC entry 4852 (class 2606 OID 16803)
-- Name: usuario usuario_correo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_correo_key UNIQUE (correo);


--
-- TOC entry 4857 (class 2606 OID 16812)
-- Name: usuario_parada usuario_parada_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_parada
    ADD CONSTRAINT usuario_parada_pkey PRIMARY KEY (usuario_id, parada_id);


--
-- TOC entry 4854 (class 2606 OID 16801)
-- Name: usuario usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id);


--
-- TOC entry 4865 (class 1259 OID 16871)
-- Name: idx_aviso_parada; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_aviso_parada ON public.aviso USING btree (parada_id);


--
-- TOC entry 4866 (class 1259 OID 16870)
-- Name: idx_aviso_usuario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_aviso_usuario ON public.aviso USING btree (usuario_id);


--
-- TOC entry 4848 (class 1259 OID 16867)
-- Name: idx_linea_autobus_autobus; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_linea_autobus_autobus ON public.linea_autobus USING btree (autobus_id);


--
-- TOC entry 4858 (class 1259 OID 16869)
-- Name: idx_monedero_usuario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_monedero_usuario ON public.monedero USING btree (usuario_id);


--
-- TOC entry 4855 (class 1259 OID 16868)
-- Name: idx_usuario_parada_parada; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_usuario_parada_parada ON public.usuario_parada USING btree (parada_id);


--
-- TOC entry 4845 (class 1259 OID 16911)
-- Name: uq_parada_ctmas; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_parada_ctmas ON public.parada USING btree (codigo_ctmas);


--
-- TOC entry 4874 (class 2606 OID 16861)
-- Name: aviso aviso_parada_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aviso
    ADD CONSTRAINT aviso_parada_id_fkey FOREIGN KEY (parada_id) REFERENCES public.parada(id) ON DELETE CASCADE;


--
-- TOC entry 4875 (class 2606 OID 16856)
-- Name: aviso aviso_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aviso
    ADD CONSTRAINT aviso_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- TOC entry 4869 (class 2606 OID 16785)
-- Name: linea_autobus linea_autobus_autobus_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.linea_autobus
    ADD CONSTRAINT linea_autobus_autobus_id_fkey FOREIGN KEY (autobus_id) REFERENCES public.autobus(id) ON DELETE CASCADE;


--
-- TOC entry 4870 (class 2606 OID 16780)
-- Name: linea_autobus linea_autobus_linea_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.linea_autobus
    ADD CONSTRAINT linea_autobus_linea_id_fkey FOREIGN KEY (linea_id) REFERENCES public.linea(id) ON DELETE CASCADE;


--
-- TOC entry 4873 (class 2606 OID 16837)
-- Name: monedero monedero_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.monedero
    ADD CONSTRAINT monedero_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- TOC entry 4876 (class 2606 OID 16924)
-- Name: parada_linea parada_linea_linea_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parada_linea
    ADD CONSTRAINT parada_linea_linea_id_fkey FOREIGN KEY (linea_id) REFERENCES public.linea(id);


--
-- TOC entry 4877 (class 2606 OID 16919)
-- Name: parada_linea parada_linea_parada_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parada_linea
    ADD CONSTRAINT parada_linea_parada_id_fkey FOREIGN KEY (parada_id) REFERENCES public.parada(id);


--
-- TOC entry 4871 (class 2606 OID 16818)
-- Name: usuario_parada usuario_parada_parada_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_parada
    ADD CONSTRAINT usuario_parada_parada_id_fkey FOREIGN KEY (parada_id) REFERENCES public.parada(id) ON DELETE CASCADE;


--
-- TOC entry 4872 (class 2606 OID 16813)
-- Name: usuario_parada usuario_parada_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_parada
    ADD CONSTRAINT usuario_parada_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


-- Completed on 2026-11-30 13:06:50

--
-- PostgreSQL database dump complete
--

\unrestrict zlFQptpza84cOlTQlrpeRmzNe6kqgyRaLDpbOSRlCgZy45ObHiPxHeZpYqohs3w

