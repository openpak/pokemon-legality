FROM mcr.microsoft.com/dotnet/sdk:10.0-alpine@sha256:044eb0d119adb0b9f8a2a9ad039742d61aa70ff17a8e9d67648464250da0193e AS build

WORKDIR /src

COPY PKHaX.csproj .

RUN dotnet restore "PKHaX.csproj"

COPY . .

RUN dotnet publish "PKHaX.csproj" -c Release -o /app/publish

# The mounted signing key must remain readable by the mapped owner. Migrate /data permissions before changing the image user.
FROM alpine:3.23.3@sha256:25109184c71bdad752c8312a8623239686a9a2071e8825f20acb8f2198c3f659
WORKDIR /app

ENV PKHAX_PORT=20170
ENV PKHAX_PRIVATE_KEY_PATH=/data/private.key
VOLUME /data
EXPOSE 20170

RUN apk add --no-cache icu-dev openssl-dev

COPY --from=build /app/publish .

ENTRYPOINT ["./PKHaX"]
