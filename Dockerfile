ARG PORT=8085

# Build stage image
#  - Defra .NET 10 development image, as in the CDP .NET backend template
#  - tag and digest written out rather than through an ARG, so Dependabot can update them
#    (it does not resolve ARGs in FROM lines); the -dotnet10.0 suffix keeps it on .NET 10
FROM defradigital/dotnetcore-development:2.1.10-dotnet10.0@sha256:4ffb71cb9c2cae3f42915bc982f176fa757c46bc44a8064ba130a9a37a2c23fb AS build

# The image runs as the non-root dotnet user. Sources go in their own folder, not straight into
#   /home/dotnet, which holds the NuGet cache and tools.
WORKDIR /home/dotnet/src
COPY --chown=dotnet:dotnet . .
RUN dotnet build --warnaserror
RUN dotnet test --test-modules WasteOrganisationsStub.Test/bin/Debug/net10.0/WasteOrganisationsStub.Test.dll --no-build
RUN dotnet publish WasteOrganisationsStub -c Release -o /home/dotnet/publish /p:UseAppHost=false

# Final production image
#  - Defra .NET 10 runtime image (Alpine); pinned as for the build stage, at the same version
FROM defradigital/dotnetcore:2.1.10-dotnet10.0@sha256:e1d6bf55e7574915abe1ca899dd9739febfa0c77ce4ca100937ad181c4de9e9e AS production

# Add curl to template.
# CDP PLATFORM HEALTHCHECK REQUIREMENT
USER root
RUN apk add --no-cache curl icu-data-full icu-libs

# The Alpine base defaults to invariant globalization; keep real cultures (en-GB, cy-GB) as on the old Debian image.
ENV DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=false

# App files stay root-owned so the dotnet user can't modify them. Not under /home/dotnet,
#   which must stay writable: TrustStore.cs imports TRUSTSTORE_* certs into ~/.dotnet.
#   COPY --from keeps the build stage's dotnet ownership, so set root explicitly.
WORKDIR /app
COPY --from=build --chown=root:root /home/dotnet/publish .
USER dotnet

ARG PORT
ENV ASPNETCORE_HTTP_PORTS=${PORT}
EXPOSE ${PORT}
ENTRYPOINT ["dotnet", "WasteOrganisationsStub.dll"]
