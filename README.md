# Projeto Spring Boot com Docker

Este repositório contém a configuração para containerizar uma aplicação Spring Boot de forma otimizada. O `Dockerfile` utiliza uma abordagem de **build multi-stage** para criar uma imagem final **distroless**, resultando em um contêiner pequeno, seguro e eficiente.

## 🚀 Tecnologias Utilizadas

* **Java 21**
* **Spring Boot 3.x**
* **Maven** (para o processo de build)
* **Docker**

## 🐳 Docker: Entendendo o Dockerfile

Nosso `Dockerfile` é projetado para criar uma imagem Docker de produção. Ele é dividido em dois estágios principais para otimizar o tamanho final e a segurança.

### Estágio 1: O Ambiente de Build (`builder`)

Este estágio é a nossa "oficina". Ele contém todas as ferramentas pesadas necessárias para compilar o código-fonte Java e empacotá-lo em um arquivo `.jar` executável.

* `FROM maven:3.9-eclipse-temurin-21 AS builder`: Começamos com uma imagem oficial do Maven que já inclui o JDK 21. Damos a ela o apelido `builder`.
* `WORKDIR /app`: Criamos um diretório de trabalho `/app` para manter tudo organizado.
* `COPY pom.xml .` e `RUN mvn dependency:go-offline`: Copiamos o `pom.xml` primeiro e baixamos as dependências. Este passo aproveita o **cache de camadas do Docker**. Se o `pom.xml` não mudar, as dependências não serão baixadas novamente em builds futuros, acelerando o processo.
* `COPY src ./src`: Copiamos o código-fonte da nossa aplicação.
* `RUN mvn package -DskipTests`: Compilamos o código e empacotamos a aplicação, gerando o arquivo `.jar` na pasta `target/`. Pulamos os testes, pois eles devem ser executados em um estágio anterior da pipeline de CI/CD.

Ao final deste estágio, temos nosso artefato (`.jar`), mas também uma imagem grande e cheia de ferramentas de build desnecessárias para a execução.

### Estágio 2: A Imagem Final (`distroless`)

Este estágio é a nossa "sala limpa". Ele cria a imagem final que será usada em produção, contendo apenas o essencial para a aplicação rodar.

* `FROM gcr.io/distroless/java21-debian12`: Usamos uma imagem **distroless** do Google. Ela contém apenas o Java Runtime Environment (JRE) e as bibliotecas essenciais do sistema operacional. **Não há shell, gerenciador de pacotes ou outras ferramentas**, o que reduz drasticamente a superfície de ataque e o tamanho da imagem.
* `COPY --from=builder /app/target/*.jar app.jar`: Aqui está a mágica do multi-stage. Copiamos **apenas** o arquivo `.jar` gerado no estágio `builder` para a nossa imagem final, deixando para trás o JDK, o Maven, o código-fonte e todas as dependências de compilação.
* `EXPOSE 8080`: Informa ao Docker que o contêiner escutará na porta 8080 em tempo de execução.
* `ENTRYPOINT ["java", "-jar", "app.jar"]`: Define o comando padrão para executar a aplicação quando o contêiner iniciar.

O resultado é uma imagem de produção leve e segura, contendo apenas a sua aplicação e o Java Runtime.

## ⚙️ Instruções de Uso

Siga os passos abaixo para construir a imagem Docker e executar o contêiner da aplicação.

### Pré-requisitos

* [Git](https://git-scm.com/)
* [Docker Engine](https://docs.docker.com/engine/install/)

### 1. Construindo a Imagem Docker (Build)

Com o Docker em execução na sua máquina, navegue até a raiz do projeto e execute o seguinte comando:

```bash
docker build -t seu-nome-de-usuario/nome-da-imagem:latest .