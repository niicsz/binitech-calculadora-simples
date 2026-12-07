FROM maven:3.9.11-eclipse-temurin-25 AS build

ARG SIMPLES_TAG=1.0.2
ARG SIMPLES_COMMIT=f90b6525e6d5823e784baecfc6fef0ad2f04b74f
ARG REGIME_TAG=1.7.3
ARG REGIME_COMMIT=354241487cc78173aa4836084b4a29c4da29d353

RUN apt-get update \
    && apt-get install -y --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN git clone --quiet --depth 1 --branch "$SIMPLES_TAG" https://github.com/ReceitaFederal/calculadora-rtc-simples-nacional.git simples \
    && test "$(git -C simples rev-parse HEAD)" = "$SIMPLES_COMMIT" \
    && git clone --quiet --depth 1 --branch "$REGIME_TAG" https://github.com/ReceitaFederal/calculadora-rtc-regime-regular.git regime \
    && test "$(git -C regime rev-parse HEAD)" = "$REGIME_COMMIT"

WORKDIR /src/simples
RUN cp -r ../regime/flyway ./flyway \
    && mkdir -p calculadora/db \
    && mvn -B --errors flyway:migrate -Dflyway.configFiles=./flyway/flyway-pro.conf \
    && test -s calculadora/db/calculadora-pro.db
RUN for v in $(env | sed -n 's/^\(OTEL_[A-Z_]*\)=.*//p'); do unset "$v"; done     && mvn -B package

FROM eclipse-temurin:25-jre AS runtime

ARG SIMPLES_TAG=1.0.2
ARG REGIME_TAG=1.7.3
LABEL org.opencontainers.image.source="https://github.com/niicsz/binitech-calculadora-simples" \
      org.opencontainers.image.description="Calculadora do Simples Nacional da Receita Federal (RTC) para uso interno do BiniTech" \
      org.opencontainers.image.licenses="MIT" \
      br.com.binitech.calculadora-simples.versao="$SIMPLES_TAG" \
      br.com.binitech.calculadora-regime-regular.versao="$REGIME_TAG"

RUN groupadd --system calculadora && useradd --system --gid calculadora --home-dir /app calculadora
WORKDIR /app
COPY --from=build /src/simples/target/api-simples-nacional.jar app.jar
COPY --from=build /src/simples/calculadora/db/calculadora-pro.db calculadora/db/calculadora-pro.db
COPY --from=build /src/simples/LICENSE licencas/calculadora-rtc-simples-nacional.txt
COPY --from=build /src/regime/LICENSE licencas/calculadora-rtc-regime-regular.txt
USER calculadora

ENV SPRING_PROFILES_ACTIVE=offline
EXPOSE 8082
ENTRYPOINT ["java", "-jar", "app.jar"]
