--
-- PostgreSQL database dump
--

\restrict KqrlxRf2iiqTiJ4mqlcshfyCw3nkbjgAOFd8XMnkmTte7EEEdDWyzg8KUaJFjNW

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-11-24 00:35:57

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 223 (class 1259 OID 24953)
-- Name: charging_point; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.charging_point (
    station_id character varying(20) NOT NULL,
    no_point smallint NOT NULL,
    tipe_id character varying(20) NOT NULL,
    status character varying(20) DEFAULT 'tersedia'::character varying NOT NULL,
    lokasi_detail character varying(150),
    CONSTRAINT charging_point_status_check CHECK (((status)::text = ANY ((ARRAY['tersedia'::character varying, 'digunakan'::character varying, 'maintenance'::character varying, 'nonaktif'::character varying])::text[])))
);


ALTER TABLE public.charging_point OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 24918)
-- Name: charging_station; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.charging_station (
    station_id character varying(20) NOT NULL,
    nama_station character varying(100) NOT NULL,
    lokasi character varying(200) NOT NULL,
    status character varying(20) DEFAULT 'aktif'::character varying NOT NULL,
    latitude numeric(9,6),
    longitude numeric(9,6),
    CONSTRAINT charging_station_status_check CHECK (((status)::text = ANY ((ARRAY['aktif'::character varying, 'nonaktif'::character varying])::text[])))
);


ALTER TABLE public.charging_station OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 24990)
-- Name: dosen; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.dosen (
    user_id character varying(20) NOT NULL,
    nidn character varying(20) NOT NULL,
    departemen character varying(100) NOT NULL
);


ALTER TABLE public.dosen OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 25023)
-- Name: jadwal_operasional; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.jadwal_operasional (
    station_id character varying(20) NOT NULL,
    hari character varying(10) NOT NULL,
    jam_buka time without time zone NOT NULL,
    jam_tutup time without time zone NOT NULL
);


ALTER TABLE public.jadwal_operasional OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 25005)
-- Name: kendaraan; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.kendaraan (
    kendaraan_id character varying(20) NOT NULL,
    user_id character varying(20) NOT NULL,
    plat_nomor character varying(15) NOT NULL,
    merek character varying(50) NOT NULL,
    model character varying(50) NOT NULL,
    tahun smallint,
    jenis_kendaraan character varying(30) NOT NULL,
    kapasitas_baterai numeric(8,2)
);


ALTER TABLE public.kendaraan OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 24974)
-- Name: mahasiswa; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mahasiswa (
    user_id character varying(20) NOT NULL,
    nim character varying(20) NOT NULL,
    program_studi character varying(100) NOT NULL,
    angkatan smallint NOT NULL
);


ALTER TABLE public.mahasiswa OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 25091)
-- Name: maintenance; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.maintenance (
    maintenance_id character varying(20) NOT NULL,
    station_id character varying(20) NOT NULL,
    no_point smallint NOT NULL,
    petugas_id character varying(20) NOT NULL,
    tanggal_mulai timestamp without time zone NOT NULL,
    tanggal_selesai timestamp without time zone,
    jenis_maintenance character varying(50) NOT NULL,
    deskripsi text,
    status character varying(20) NOT NULL,
    CONSTRAINT maintenance_check CHECK (((tanggal_selesai IS NULL) OR (tanggal_selesai >= tanggal_mulai)))
);


ALTER TABLE public.maintenance OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 24929)
-- Name: pengguna; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pengguna (
    user_id character varying(20) NOT NULL,
    nama character varying(100) NOT NULL,
    email character varying(254) NOT NULL,
    no_hp character varying(20),
    status_aktif smallint DEFAULT 1 NOT NULL,
    CONSTRAINT pengguna_status_aktif_check CHECK ((status_aktif = ANY (ARRAY[0, 1])))
);


ALTER TABLE public.pengguna OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 24942)
-- Name: petugas; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.petugas (
    petugas_id character varying(20) NOT NULL,
    nama character varying(100) NOT NULL,
    no_hp character varying(20),
    keahlian character varying(100) NOT NULL,
    status_aktif smallint DEFAULT 1 NOT NULL,
    CONSTRAINT petugas_status_aktif_check CHECK ((status_aktif = ANY (ARRAY[0, 1])))
);


ALTER TABLE public.petugas OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 25037)
-- Name: reservasi; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.reservasi (
    reservasi_id character varying(20) NOT NULL,
    user_id character varying(20) NOT NULL,
    station_id character varying(20) NOT NULL,
    no_point smallint NOT NULL,
    waktu_mulai timestamp without time zone NOT NULL,
    waktu_selesai timestamp without time zone NOT NULL,
    status character varying(20) NOT NULL,
    dibuat_pada timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT reservasi_check CHECK ((waktu_selesai > waktu_mulai))
);


ALTER TABLE public.reservasi OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 25061)
-- Name: sesi_charging; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sesi_charging (
    sesi_id character varying(20) NOT NULL,
    user_id character varying(20) NOT NULL,
    kendaraan_id character varying(20) NOT NULL,
    station_id character varying(20) NOT NULL,
    no_point smallint NOT NULL,
    waktu_mulai timestamp without time zone NOT NULL,
    waktu_selesai timestamp without time zone,
    energi_digunakan numeric(10,2),
    biaya numeric(12,2),
    status character varying(20) NOT NULL,
    CONSTRAINT sesi_charging_biaya_check CHECK (((biaya IS NULL) OR (biaya >= (0)::numeric))),
    CONSTRAINT sesi_charging_check CHECK (((waktu_selesai IS NULL) OR (waktu_selesai > waktu_mulai))),
    CONSTRAINT sesi_charging_energi_digunakan_check CHECK (((energi_digunakan IS NULL) OR (energi_digunakan >= (0)::numeric)))
);


ALTER TABLE public.sesi_charging OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 24907)
-- Name: tipe_charger; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tipe_charger (
    tipe_id character varying(20) NOT NULL,
    nama_tipe character varying(50) NOT NULL,
    daya_maksimal numeric(8,2) NOT NULL,
    jenis_konektor character varying(50) NOT NULL,
    deskripsi text
);


ALTER TABLE public.tipe_charger OWNER TO postgres;

--
-- TOC entry 5117 (class 0 OID 24953)
-- Dependencies: 223
-- Data for Name: charging_point; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.charging_point (station_id, no_point, tipe_id, status, lokasi_detail) FROM stdin;
ST001	1	T001	tersedia	Area parkir utara
ST002	1	T002	digunakan	Area parkir utama
ST003	1	T003	tersedia	Area parkir timur
ST004	1	T004	nonaktif	Area parkir asrama
ST005	1	T005	maintenance	Area parkir fakultas
\.


--
-- TOC entry 5114 (class 0 OID 24918)
-- Dependencies: 220
-- Data for Name: charging_station; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.charging_station (station_id, nama_station, lokasi, status, latitude, longitude) FROM stdin;
ST001	Station GWW	Gedung Graha Widya Wisuda	aktif	-6.558000	106.725000
ST002	Station Rektorat	Gedung Rektorat IPB	aktif	-6.559000	106.727000
ST003	Station Perpustakaan	Perpustakaan IPB	aktif	-6.562000	106.728000
ST004	Station Asrama	Area Asrama Mahasiswa IPB	nonaktif	-6.555000	106.730000
ST005	Station FAPERTA	Fakultas Pertanian IPB	aktif	-6.561000	106.724000
\.


--
-- TOC entry 5119 (class 0 OID 24990)
-- Dependencies: 225
-- Data for Name: dosen; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.dosen (user_id, nidn, departemen) FROM stdin;
U006	0011223344	Ilmu Komputer
U007	0011223345	Matematika
U008	0011223346	Ilmu Komputer
U009	0011223347	Statistika
U010	0011223348	Ilmu Komputer
\.


--
-- TOC entry 5121 (class 0 OID 25023)
-- Dependencies: 227
-- Data for Name: jadwal_operasional; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.jadwal_operasional (station_id, hari, jam_buka, jam_tutup) FROM stdin;
ST001	Senin	07:00:00	21:00:00
ST002	Selasa	07:00:00	21:00:00
ST003	Rabu	08:00:00	20:00:00
ST004	Kamis	07:00:00	18:00:00
ST005	Jumat	07:00:00	21:00:00
\.


--
-- TOC entry 5120 (class 0 OID 25005)
-- Dependencies: 226
-- Data for Name: kendaraan; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.kendaraan (kendaraan_id, user_id, plat_nomor, merek, model, tahun, jenis_kendaraan, kapasitas_baterai) FROM stdin;
K001	U001	F 1234 AA	Hyundai	Ioniq 5	2024	Mobil listrik	58.00
K002	U002	F 2345 BB	Wuling	Air EV	2023	Mobil listrik	26.70
K003	U003	F 3456 CC	Nissan	Leaf	2022	Mobil listrik	40.00
K004	U004	F 4567 DD	BYD	Dolphin	2024	Mobil listrik	44.90
K005	U005	F 5678 EE	Hyundai	Kona Electric	2023	Mobil listrik	48.60
\.


--
-- TOC entry 5118 (class 0 OID 24974)
-- Dependencies: 224
-- Data for Name: mahasiswa; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mahasiswa (user_id, nim, program_studi, angkatan) FROM stdin;
U001	M0405251001	Kecerdasan Buatan	2025
U002	M0405251002	Ilmu Komputer	2025
U003	M0405251003	Kecerdasan Buatan	2025
U004	M0405251004	Ilmu Komputer	2025
U005	M0405251005	Kecerdasan Buatan	2025
\.


--
-- TOC entry 5124 (class 0 OID 25091)
-- Dependencies: 230
-- Data for Name: maintenance; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.maintenance (maintenance_id, station_id, no_point, petugas_id, tanggal_mulai, tanggal_selesai, jenis_maintenance, deskripsi, status) FROM stdin;
M001	ST005	1	P001	2026-11-10 08:00:00	2026-11-10 12:00:00	Pemeriksaan rutin	Pemeriksaan kondisi konektor	selesai
M002	ST004	1	P002	2026-11-11 09:00:00	2026-11-11 13:00:00	Perbaikan perangkat	Pemeriksaan sistem pengisian	selesai
M003	ST005	1	P003	2026-11-12 08:00:00	2026-11-12 11:00:00	Penggantian komponen	Penggantian komponen konektor	selesai
M004	ST004	1	P004	2026-11-13 10:00:00	\N	Pemeriksaan kelistrikan	Pemeriksaan instalasi listrik	berlangsung
M005	ST005	1	P005	2026-11-14 08:00:00	2026-11-14 10:00:00	Inspeksi perangkat	Inspeksi kondisi fisik charger	selesai
\.


--
-- TOC entry 5115 (class 0 OID 24929)
-- Dependencies: 221
-- Data for Name: pengguna; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.pengguna (user_id, nama, email, no_hp, status_aktif) FROM stdin;
U001	Andi Pratama	andi001@example.com	081234560001	1
U002	Budi Santoso	budi002@example.com	081234560002	1
U003	Citra Lestari	citra003@example.com	081234560003	1
U004	Dina Maharani	dina004@example.com	081234560004	1
U005	Eka Putri	eka005@example.com	081234560005	1
U006	Fajar Nugroho	fajar006@example.com	081234560006	1
U007	Gita Permata	gita007@example.com	081234560007	1
U008	Hendra Wijaya	hendra008@example.com	081234560008	1
U009	Intan Puspita	intan009@example.com	081234560009	1
U010	Joko Susilo	joko010@example.com	081234560010	1
\.


--
-- TOC entry 5116 (class 0 OID 24942)
-- Dependencies: 222
-- Data for Name: petugas; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.petugas (petugas_id, nama, no_hp, keahlian, status_aktif) FROM stdin;
P001	Rudi Hartono	081234561001	Teknisi listrik	1
P002	Sinta Amelia	081234561002	Teknisi charger	1
P003	Agus Setiawan	081234561003	Pemeliharaan perangkat	1
P004	Dewi Anggraini	081234561004	Teknisi kelistrikan	1
P005	Rizky Firmansyah	081234561005	Inspeksi perangkat	1
\.


--
-- TOC entry 5122 (class 0 OID 25037)
-- Dependencies: 228
-- Data for Name: reservasi; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.reservasi (reservasi_id, user_id, station_id, no_point, waktu_mulai, waktu_selesai, status, dibuat_pada) FROM stdin;
R001	U001	ST001	1	2026-11-18 08:00:00	2026-11-18 09:00:00	selesai	2026-11-17 20:38:49.39353
R002	U002	ST002	1	2026-11-18 09:00:00	2026-11-18 10:00:00	dikonfirmasi	2026-11-17 20:38:49.39353
R003	U003	ST003	1	2026-11-18 10:00:00	2026-11-18 11:00:00	selesai	2026-11-17 20:38:49.39353
R004	U004	ST001	1	2026-11-19 08:00:00	2026-11-19 09:00:00	dikonfirmasi	2026-11-17 20:38:49.39353
R005	U005	ST002	1	2026-11-19 10:00:00	2026-11-19 11:00:00	dibatalkan	2026-11-17 20:38:49.39353
\.


--
-- TOC entry 5123 (class 0 OID 25061)
-- Dependencies: 229
-- Data for Name: sesi_charging; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sesi_charging (sesi_id, user_id, kendaraan_id, station_id, no_point, waktu_mulai, waktu_selesai, energi_digunakan, biaya, status) FROM stdin;
S001	U001	K001	ST001	1	2026-11-17 08:00:00	2026-11-17 09:00:00	25.50	50000.00	selesai
S002	U002	K002	ST002	1	2026-11-17 09:00:00	2026-11-17 10:00:00	15.00	30000.00	selesai
S003	U003	K003	ST003	1	2026-11-17 10:00:00	2026-11-17 11:00:00	30.00	60000.00	selesai
S004	U004	K004	ST001	1	2026-11-17 11:00:00	2026-11-17 12:00:00	20.00	40000.00	selesai
S005	U005	K005	ST002	1	2026-11-17 13:00:00	\N	\N	\N	berlangsung
\.


--
-- TOC entry 5113 (class 0 OID 24907)
-- Dependencies: 219
-- Data for Name: tipe_charger; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tipe_charger (tipe_id, nama_tipe, daya_maksimal, jenis_konektor, deskripsi) FROM stdin;
T001	AC Charging	7.40	Type 2	Pengisian daya AC standar
T002	DC Fast Charging	50.00	CCS2	Pengisian daya cepat
T003	DC Ultra Fast	100.00	CCS2	Pengisian daya ultra cepat
T004	AC Portable	3.50	Type 2	Pengisian daya AC portabel
T005	DC Fast Charging	60.00	CHAdeMO	Pengisian daya cepat
\.


--
-- TOC entry 4926 (class 2606 OID 24963)
-- Name: charging_point charging_point_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.charging_point
    ADD CONSTRAINT charging_point_pkey PRIMARY KEY (station_id, no_point);


--
-- TOC entry 4916 (class 2606 OID 24928)
-- Name: charging_station charging_station_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.charging_station
    ADD CONSTRAINT charging_station_pkey PRIMARY KEY (station_id);


--
-- TOC entry 4933 (class 2606 OID 24999)
-- Name: dosen dosen_nidn_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dosen
    ADD CONSTRAINT dosen_nidn_key UNIQUE (nidn);


--
-- TOC entry 4935 (class 2606 OID 24997)
-- Name: dosen dosen_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dosen
    ADD CONSTRAINT dosen_pkey PRIMARY KEY (user_id);


--
-- TOC entry 4941 (class 2606 OID 25031)
-- Name: jadwal_operasional jadwal_operasional_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.jadwal_operasional
    ADD CONSTRAINT jadwal_operasional_pkey PRIMARY KEY (station_id, hari);


--
-- TOC entry 4937 (class 2606 OID 25015)
-- Name: kendaraan kendaraan_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kendaraan
    ADD CONSTRAINT kendaraan_pkey PRIMARY KEY (kendaraan_id);


--
-- TOC entry 4939 (class 2606 OID 25017)
-- Name: kendaraan kendaraan_plat_nomor_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kendaraan
    ADD CONSTRAINT kendaraan_plat_nomor_key UNIQUE (plat_nomor);


--
-- TOC entry 4929 (class 2606 OID 24984)
-- Name: mahasiswa mahasiswa_nim_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mahasiswa
    ADD CONSTRAINT mahasiswa_nim_key UNIQUE (nim);


--
-- TOC entry 4931 (class 2606 OID 24982)
-- Name: mahasiswa mahasiswa_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mahasiswa
    ADD CONSTRAINT mahasiswa_pkey PRIMARY KEY (user_id);


--
-- TOC entry 4952 (class 2606 OID 25105)
-- Name: maintenance maintenance_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance
    ADD CONSTRAINT maintenance_pkey PRIMARY KEY (maintenance_id);


--
-- TOC entry 4920 (class 2606 OID 24941)
-- Name: pengguna pengguna_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pengguna
    ADD CONSTRAINT pengguna_email_key UNIQUE (email);


--
-- TOC entry 4922 (class 2606 OID 24939)
-- Name: pengguna pengguna_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pengguna
    ADD CONSTRAINT pengguna_pkey PRIMARY KEY (user_id);


--
-- TOC entry 4924 (class 2606 OID 24952)
-- Name: petugas petugas_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.petugas
    ADD CONSTRAINT petugas_pkey PRIMARY KEY (petugas_id);


--
-- TOC entry 4945 (class 2606 OID 25050)
-- Name: reservasi reservasi_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reservasi
    ADD CONSTRAINT reservasi_pkey PRIMARY KEY (reservasi_id);


--
-- TOC entry 4949 (class 2606 OID 25075)
-- Name: sesi_charging sesi_charging_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sesi_charging
    ADD CONSTRAINT sesi_charging_pkey PRIMARY KEY (sesi_id);


--
-- TOC entry 4914 (class 2606 OID 24917)
-- Name: tipe_charger tipe_charger_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipe_charger
    ADD CONSTRAINT tipe_charger_pkey PRIMARY KEY (tipe_id);


--
-- TOC entry 4950 (class 1259 OID 25123)
-- Name: idx_maintenance_station; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_maintenance_station ON public.maintenance USING btree (station_id);


--
-- TOC entry 4927 (class 1259 OID 25118)
-- Name: idx_point_tipe; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_point_tipe ON public.charging_point USING btree (tipe_id);


--
-- TOC entry 4942 (class 1259 OID 25119)
-- Name: idx_reservasi_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_reservasi_user ON public.reservasi USING btree (user_id);


--
-- TOC entry 4943 (class 1259 OID 25120)
-- Name: idx_reservasi_waktu; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_reservasi_waktu ON public.reservasi USING btree (waktu_mulai, waktu_selesai);


--
-- TOC entry 4946 (class 1259 OID 25121)
-- Name: idx_sesi_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sesi_user ON public.sesi_charging USING btree (user_id);


--
-- TOC entry 4947 (class 1259 OID 25122)
-- Name: idx_sesi_waktu; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sesi_waktu ON public.sesi_charging USING btree (waktu_mulai);


--
-- TOC entry 4917 (class 1259 OID 25116)
-- Name: idx_station_lokasi; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_station_lokasi ON public.charging_station USING btree (lokasi);


--
-- TOC entry 4918 (class 1259 OID 25117)
-- Name: idx_station_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_station_status ON public.charging_station USING btree (status);


--
-- TOC entry 4953 (class 2606 OID 24964)
-- Name: charging_point charging_point_station_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.charging_point
    ADD CONSTRAINT charging_point_station_id_fkey FOREIGN KEY (station_id) REFERENCES public.charging_station(station_id);


--
-- TOC entry 4954 (class 2606 OID 24969)
-- Name: charging_point charging_point_tipe_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.charging_point
    ADD CONSTRAINT charging_point_tipe_id_fkey FOREIGN KEY (tipe_id) REFERENCES public.tipe_charger(tipe_id);


--
-- TOC entry 4956 (class 2606 OID 25000)
-- Name: dosen dosen_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dosen
    ADD CONSTRAINT dosen_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.pengguna(user_id);


--
-- TOC entry 4958 (class 2606 OID 25032)
-- Name: jadwal_operasional jadwal_operasional_station_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.jadwal_operasional
    ADD CONSTRAINT jadwal_operasional_station_id_fkey FOREIGN KEY (station_id) REFERENCES public.charging_station(station_id);


--
-- TOC entry 4957 (class 2606 OID 25018)
-- Name: kendaraan kendaraan_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kendaraan
    ADD CONSTRAINT kendaraan_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.pengguna(user_id);


--
-- TOC entry 4955 (class 2606 OID 24985)
-- Name: mahasiswa mahasiswa_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mahasiswa
    ADD CONSTRAINT mahasiswa_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.pengguna(user_id);


--
-- TOC entry 4964 (class 2606 OID 25111)
-- Name: maintenance maintenance_petugas_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance
    ADD CONSTRAINT maintenance_petugas_id_fkey FOREIGN KEY (petugas_id) REFERENCES public.petugas(petugas_id);


--
-- TOC entry 4965 (class 2606 OID 25106)
-- Name: maintenance maintenance_station_id_no_point_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance
    ADD CONSTRAINT maintenance_station_id_no_point_fkey FOREIGN KEY (station_id, no_point) REFERENCES public.charging_point(station_id, no_point);


--
-- TOC entry 4959 (class 2606 OID 25056)
-- Name: reservasi reservasi_station_id_no_point_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reservasi
    ADD CONSTRAINT reservasi_station_id_no_point_fkey FOREIGN KEY (station_id, no_point) REFERENCES public.charging_point(station_id, no_point);


--
-- TOC entry 4960 (class 2606 OID 25051)
-- Name: reservasi reservasi_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reservasi
    ADD CONSTRAINT reservasi_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.pengguna(user_id);


--
-- TOC entry 4961 (class 2606 OID 25081)
-- Name: sesi_charging sesi_charging_kendaraan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sesi_charging
    ADD CONSTRAINT sesi_charging_kendaraan_id_fkey FOREIGN KEY (kendaraan_id) REFERENCES public.kendaraan(kendaraan_id);


--
-- TOC entry 4962 (class 2606 OID 25086)
-- Name: sesi_charging sesi_charging_station_id_no_point_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sesi_charging
    ADD CONSTRAINT sesi_charging_station_id_no_point_fkey FOREIGN KEY (station_id, no_point) REFERENCES public.charging_point(station_id, no_point);


--
-- TOC entry 4963 (class 2606 OID 25076)
-- Name: sesi_charging sesi_charging_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sesi_charging
    ADD CONSTRAINT sesi_charging_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.pengguna(user_id);


-- Completed on 2026-11-24 00:35:57

--
-- PostgreSQL database dump complete
--

\unrestrict KqrlxRf2iiqTiJ4mqlcshfyCw3nkbjgAOFd8XMnkmTte7EEEdDWyzg8KUaJFjNW

