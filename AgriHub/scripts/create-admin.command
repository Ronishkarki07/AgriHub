#!/bin/zsh
set -e
cd "${0:A:h}/.."

read -r 'AGRIHUB_SETUP_EMAIL?Admin email: '
read -rs 'AGRIHUB_SETUP_PASSWORD?Admin password: '
echo
export AGRIHUB_SETUP_EMAIL AGRIHUB_SETUP_PASSWORD

mvn spring-boot:run -Dspring-boot.run.profiles=setup-admin \
  -Dspring-boot.run.arguments=--spring.main.web-application-type=none
