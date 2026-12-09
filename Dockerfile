# Imagen con maven y jdk completo para construir la aplicación
FROM maven:3.9-eclipse-temurin-17 AS build

WORKDIR /build

# Primero se copian únicamente las dependencias para que docker recicle esta capa
COPY pom.xml .
RUN mvn -B dependency:go-offline

# Se copia la aplicación en otra capa
COPY src ./src
RUN mvn -B verify

# Imagen solo con runtime como base para el contenedor publicado
FROM eclipse-temurin:17-jre-alpine

ENV LANG=C.UTF-8

WORKDIR /app

# Usuario no root con permisos de escritura en /app (para puntuaciones.csv)
RUN addgroup -S appgroup && adduser -S appuser -G appgroup \
    && chown -R appuser:appgroup /app

COPY --from=build --chown=appuser:appgroup /build/target/ahorcado-*.jar /app/ahorcado.jar
COPY --from=build --chown=appuser:appgroup /build/src/main/resources/palabras.txt /app/palabras.txt

USER appuser

ENTRYPOINT ["java", "-Dfile.encoding=UTF-8", "-jar", "/app/ahorcado.jar"]
