# ----- Estagio 1: Build -----
# Usando a imagem completa do Maven e JDK para compilar a aplicacao
FROM maven:3.9-eclipse-temurin-21 AS builder

WORKDIR /app

# Copia o pom.xml para aproveitar o cache de camadas do Docker
# As dependências so serao baixadas novamente se o pom.xml mudar
COPY pom.xml .
RUN mvn dependency:go-offline

# Copiando o resto do codigo-fonte da aplicacao.
COPY src ./src

# Compilando e empacotando a aplicacao
# Pulando os testes para acelerar o processo de build e rodar em outro estagio da pipeline
RUN mvn package -DskipTests

# ----- Estagio 2: Final [Distroless] -----
# Usando imagem limpa e pequena
FROM gcr.io/distroless/java21-debian12

WORKDIR /app

# Copiando apenas o artefato que foi compilado no estágio de build
COPY --from=builder /app/target/*jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
