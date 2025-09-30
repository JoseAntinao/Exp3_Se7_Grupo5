
-- # Usuario: PRY2204_S7


-- Limpieza 
DROP TABLE DOMINIO CASCADE CONSTRAINTS;
DROP TABLE TITULACION CASCADE CONSTRAINTS;
DROP TABLE PERSONAL CASCADE CONSTRAINTS;
DROP TABLE COMPANIA CASCADE CONSTRAINTS;
DROP TABLE COMUNA CASCADE CONSTRAINTS;
DROP TABLE REGION CASCADE CONSTRAINTS;
DROP TABLE IDIOMA CASCADE CONSTRAINTS;
DROP TABLE ESTADO_CIVIL CASCADE CONSTRAINTS;
DROP TABLE GENERO CASCADE CONSTRAINTS;
DROP TABLE TITULO CASCADE CONSTRAINTS;

DROP SEQUENCE COMUNA_SEQ;
DROP SEQUENCE COMPANIA_SEQ;

-- ######################################################################
-- CASO 1: IMPLEMENTACIÓN DEL MODELO (DDL)
-- Creación de tablas

-- 1. Tablas Independientes (sin FKs)

-- TABLA REGION (Inicia en 7, incrementa en 2, usa IDENTITY) 
CREATE TABLE REGION (
    id_region       NUMBER(2)
        GENERATED ALWAYS AS IDENTITY (START WITH 7 INCREMENT BY 2)
        CONSTRAINT REGION_PK PRIMARY KEY,
    nombre_region   VARCHAR2(25) NOT NULL
);

-- TABLA IDIOMA (Inicia en 25, incrementa en 3, usa IDENTITY) 
CREATE TABLE IDIOMA (
    id_idioma       NUMBER(3)
        GENERATED ALWAYS AS IDENTITY (START WITH 25 INCREMENT BY 3)
        CONSTRAINT IDIOMA_PK PRIMARY KEY,
    nombre_idioma   VARCHAR2(30) NOT NULL
);

-- TABLA ESTADO_CIVIL
CREATE TABLE ESTADO_CIVIL (
    id_estado_civil     VARCHAR2(2)
        CONSTRAINT ESTADO_CIVIL_PK PRIMARY KEY,
    descripcion_est_civil VARCHAR2(25) NOT NULL
);

-- TABLA GENERO
CREATE TABLE GENERO (
    id_genero       VARCHAR2(2)
        CONSTRAINT GENERO_PK PRIMARY KEY,
    descripcion_genero VARCHAR2(25) NOT NULL
);

-- TABLA TITULO
CREATE TABLE TITULO (
    id_titulo       VARCHAR2(2)
        CONSTRAINT TITULO_PK PRIMARY KEY,
    descripcion_titulo VARCHAR2(60) NOT NULL
);

-- 2. Tablas con baja dependencia

-- TABLA COMUNA (FK a REGION)
-- TABLA COMUNA (PK compuesta por id_comuna y cod_region)
CREATE TABLE COMUNA (
    id_comuna       NUMBER(5), 
    comuna_nombre   VARCHAR2(25) NOT NULL,
    cod_region      NUMBER(2) NOT NULL,
    
    -- Definición de la Clave Primaria compuesta
    CONSTRAINT COMUNA_PK PRIMARY KEY (id_comuna, cod_region),
    
    CONSTRAINT COMUNA_FK_REGION FOREIGN KEY (cod_region)
        REFERENCES REGION (id_region)
);

-- TABLA COMPANIA (FK a COMUNA y REGION)
CREATE TABLE COMPANIA (
    id_empresa      NUMBER(2)
        CONSTRAINT COMPANIA_PK PRIMARY KEY,
    nombre_empresa  VARCHAR2(25) NOT NULL,
    calle           VARCHAR2(50),
    numeracion      NUMBER(5),
    renta_promedio  NUMBER(10),
    pct_aumento     NUMBER(4,3),
    cod_comuna      NUMBER(5),
    cod_region      NUMBER(2),
    CONSTRAINT COMPANIA_UN_NOMBRE UNIQUE (nombre_empresa),
    CONSTRAINT COMPANIA_FK_COMUNA FOREIGN KEY (cod_comuna, cod_region)
        REFERENCES COMUNA (id_comuna, cod_region) 
);

-- 3. TABLA PERSONAL 
CREATE TABLE PERSONAL (
    rut_persona         NUMBER(8)
        CONSTRAINT PERSONAL_PK PRIMARY KEY,
    dv_persona          CHAR(1) NOT NULL,
    primer_nombre       VARCHAR2(25) NOT NULL,
    segundo_nombre      VARCHAR2(25),
    primer_apellido     VARCHAR2(25) NOT NULL,
    segundo_apellido    VARCHAR2(25) NOT NULL,
    fecha_contratacion  DATE NOT NULL,
    fecha_nacimiento    DATE NOT NULL,
    email               VARCHAR2(100),
    calle               VARCHAR2(50),
    numeracion          NUMBER(5),
    sueldo              NUMBER(5) NOT NULL,
    cod_comuna          NUMBER(5),
    cod_region          NUMBER(2),
    cod_genero          VARCHAR2(2),
    cod_estado_civil    VARCHAR2(2),
    id_empresa          NUMBER(2),
    encargado_rut       NUMBER(8), 
    CONSTRAINT PERSONAL_FK_COMPANIA FOREIGN KEY (id_empresa)
        REFERENCES COMPANIA (id_empresa),
    CONSTRAINT PERSONAL_FK_COMUNA FOREIGN KEY (cod_comuna, cod_region)
        REFERENCES COMUNA (id_comuna, cod_region),
    CONSTRAINT PERSONAL_FK_GENERO FOREIGN KEY (cod_genero)
        REFERENCES GENERO (id_genero),
    CONSTRAINT PERSONAL_FK_ESTADO_CIVIL FOREIGN KEY (cod_estado_civil)
        REFERENCES ESTADO_CIVIL (id_estado_civil),
    CONSTRAINT PERSONAL_FK_ENCARGADO FOREIGN KEY (encargado_rut)
        REFERENCES PERSONAL (rut_persona)
);

-- 4. TABLA TITULACION (PK compuesta, FK a TITULO y PERSONAL)
CREATE TABLE TITULACION (
    cod_titulo          VARCHAR2(2),
    persona_rut         NUMBER(8),
    fecha_titulacion    DATE NOT NULL,
    CONSTRAINT TITULACION_PK PRIMARY KEY (cod_titulo, persona_rut),
    CONSTRAINT TITULACION_FK_TITULO FOREIGN KEY (cod_titulo)
        REFERENCES TITULO (id_titulo),
    CONSTRAINT TITULACION_FK_PERSONAL FOREIGN KEY (persona_rut)
        REFERENCES PERSONAL (rut_persona)
);

-- TABLA DOMINIO (PK compuesta, FK a IDIOMA y PERSONAL)
CREATE TABLE DOMINIO (
    id_idioma           NUMBER(3),
    persona_rut         NUMBER(8),
    nivel               VARCHAR2(25) NOT NULL,
    CONSTRAINT DOMINIO_PK PRIMARY KEY (id_idioma, persona_rut),
    CONSTRAINT DOMINIO_FK_IDIOMA FOREIGN KEY (id_idioma)
        REFERENCES IDIOMA (id_idioma),
    CONSTRAINT DOMINIO_FK_PERSONAL FOREIGN KEY (persona_rut)
        REFERENCES PERSONAL (rut_persona)
);


-- ######################################################################
-- CASO 2: MODIFICACIÓN DEL MODELO (ALTER TABLE)
-- 1. El email de una persona, aunque opcional, no se debe repetir
ALTER TABLE PERSONAL
ADD CONSTRAINT PERSONAL_UN_EMAIL UNIQUE (email);

-- 2. El dígito verificador del RUN (dv_persona) verificacion
ALTER TABLE PERSONAL
ADD CONSTRAINT PERSONAL_CK_DV CHECK (dv_persona IN ('0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'K'));

-- 3. El sueldo mínimo del personal es de 450.000 pesos
ALTER TABLE PERSONAL
ADD CONSTRAINT PERSONAL_CK_SUELDO CHECK (sueldo >= 450000);


-- ######################################################################
-- CASO 3: POBLAMIENTO DEL MODELO (DML)
-- SECUENCIA COMUNA (Inicia en 1101, incrementa en 6) 
CREATE SEQUENCE COMUNA_SEQ
START WITH 1101
INCREMENT BY 6
NOMAXVALUE
NOCYCLE;

-- SECUENCIA COMPANIA (Inicia en 10, incrementa en 5) 
CREATE SEQUENCE COMPANIA_SEQ
START WITH 10
INCREMENT BY 5
NOMAXVALUE
NOCYCLE;

-- Inserción de Datos

-- 1. TABLA REGION 
INSERT INTO REGION (nombre_region) VALUES ('ARICA Y PARINACOTA');
INSERT INTO REGION (nombre_region) VALUES ('METROPOLITANA');
INSERT INTO REGION (nombre_region) VALUES ('LA ARAUCANIA');

-- 2. TABLA IDIOMA 
INSERT INTO IDIOMA (nombre_idioma) VALUES ('Ingles');
INSERT INTO IDIOMA (nombre_idioma) VALUES ('Chino');
INSERT INTO IDIOMA (nombre_idioma) VALUES ('Aleman');
INSERT INTO IDIOMA (nombre_idioma) VALUES ('Espanol');
INSERT INTO IDIOMA (nombre_idioma) VALUES ('Frances');

-- 3. TABLA COMUNA 
INSERT INTO COMUNA (id_comuna, comuna_nombre, cod_region) VALUES (COMUNA_SEQ.NEXTVAL, 'Arica', 7);     
INSERT INTO COMUNA (id_comuna, comuna_nombre, cod_region) VALUES (COMUNA_SEQ.NEXTVAL, 'Santiago', 9); 
INSERT INTO COMUNA (id_comuna, comuna_nombre, cod_region) VALUES (COMUNA_SEQ.NEXTVAL, 'Temuco', 11);   

-- 4. TABLA COMPANIA 
INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (COMPANIA_SEQ.NEXTVAL, 'CCyRojas', 'Amapolas', 506, 1857000, 0.5, 1101, 7);
INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (COMPANIA_SEQ.NEXTVAL, 'SenTTy', 'Los Alamos', 3490, 897000, 0.025, 1101, 7); 
INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (COMPANIA_SEQ.NEXTVAL, 'Praxia LTDA', 'Las Camelias', 11098, 2157000, 0.035, 1107, 9);
INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (COMPANIA_SEQ.NEXTVAL, 'TIC spa', 'FLORES S.A.', 4357, 857000, NULL, 1107, 9); 
INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (COMPANIA_SEQ.NEXTVAL, 'SANTANA LTDA', 'AVDA VIC. MACKENA', 106, 757000, 0.015, 1101, 7); 
INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (COMPANIA_SEQ.NEXTVAL, 'FLORES Y ASOCIADOS', 'PEDRO LATORRE', 557, 589000, 0.015, 1107, 9); 
INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (COMPANIA_SEQ.NEXTVAL, 'J.A. HOFFMAN', 'LATINA D.32', 509, 1857000, 0.025, 1113, 11); 
INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (COMPANIA_SEQ.NEXTVAL, 'CAGLIARI D.', 'ALAMEDA', 206, 1857000, NULL, 1107, 9); 
INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (COMPANIA_SEQ.NEXTVAL, 'Rojas HNOS LTDA', 'SUCRE', 106, 957000, 0.005, 1113, 11);
INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (COMPANIA_SEQ.NEXTVAL, 'FRIENDS P. S.A', 'SUECIA', 506, 857000, 0.015, 1113, 11); 


-- ######################################################################
-- CASO 4: RECUPERACIÓN DE DATOS (SELECT)

SELECT
    nombre_empresa AS "Nombre Empresa",
    -- Concatenación de Calle y Numeración para la Dirección
    calle || ' ' || numeracion AS "Dirección",
    renta_promedio AS "Renta Promedio",
    -- Cálculo de la Simulación de Renta
    ROUND(renta_promedio * (1 + NVL(pct_aumento, 0))) AS "Simulación de Renta"
FROM
    COMPANIA
ORDER BY
    "Renta Promedio" DESC,  -- Ordenar por Renta Promedio Mayor a Menor
    "Nombre Empresa" ASC;   -- En caso de empate, por Nombre Empresa Alfabéticamente

-- INFORME 2: Nueva simulación renta promedio (15% adicional) 
-- Se requiere aumentar el porcentaje de aumento actual en 15% (0.15)
SELECT
    id_empresa AS "CODIGO",
    nombre_empresa AS "EMPRESA",
    renta_promedio AS "PROM RENTA ACTUAL",
    -- Cálculo del nuevo porcentaje: pct_aumento + 0.15
    NVL(pct_aumento, 0) + 0.15 AS "PCT AUMENTADO EN 15%",
    -- Cálculo de la Renta Aumentada
    -- Se usa el nuevo porcentaje 
    ROUND(renta_promedio * (NVL(pct_aumento, 0) + 0.15)) AS "RENTA AUMENTADA"
FROM
    COMPANIA
ORDER BY
    "PROM RENTA ACTUAL" ASC,  -- Ordenar por Renta Promedio Actual (Ascendente) 
    "EMPRESA" DESC;           -- Posteriormente por Nombre de la Empresa (Descendente



