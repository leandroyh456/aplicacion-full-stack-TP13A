# TP13A — Gobernanza de Procesos, Automatización y Tríada CIA

## Objetivo

El objetivo del TP13A es fortalecer los procesos de automatización y seguridad de la aplicación **Notes App**, aplicando controles relacionados con la **Tríada CIA**:

* **Confidencialidad:** proteger información y archivos mediante permisos adecuados y el principio de privilegio mínimo.
* **Integridad:** generar backups que permitan conservar una copia de los archivos de la aplicación.
* **Disponibilidad:** generar reportes del estado de los recursos del sistema, principalmente CPU y disco.

Además, se realizó un análisis manual de seguridad utilizando **OWASP ZAP**, con el objetivo de identificar posibles problemas de configuración y seguridad antes de avanzar hacia la automatización de controles.

---

# Paso 1 — Automatización para la Disponibilidad e Integridad

Se desarrolló el script:

```text
scripts/sistema.sh
```

El script utiliza:

```bash
set -euo pipefail
```

Esta configuración permite que el script se detenga ante errores, variables no definidas o errores dentro de pipelines, evitando continuar con una ejecución que pueda generar resultados incompletos.

## Backup de la aplicación

El script genera un backup comprimido de la aplicación mediante `tar` y lo identifica utilizando un timestamp.

Ejemplo:

```text
backups/notes_app-20260827-112249.tar.gz
```

También se genera una copia con nombre fijo:

```text
backups/notes_app.tar.gz
```

El backup se relaciona con el pilar de **Integridad**, ya que permite conservar una copia de los archivos de la aplicación y verificar posteriormente que dicha copia exista y no se encuentre vacía.

El backup utiliza un nombre con fecha y hora para evitar sobrescribir las ejecuciones anteriores.

## Reporte de CPU

El script genera un reporte del estado del procesador:

```text
backups/reportes/cpu-20260827-112249.txt
```

El reporte incluye información obtenida mediante:

```bash
uptime
lscpu
```

Este control se relaciona con la **Disponibilidad**, porque permite consultar información sobre el estado y las características de los recursos de procesamiento del sistema.

## Reporte de Disco

También se genera un reporte del espacio disponible:

```text
backups/reportes/disco-20260827-112249.txt
```

Para obtener esta información se utiliza:

```bash
df -h
```

Este control se relaciona con la **Disponibilidad**, ya que permite detectar situaciones de falta de espacio en los sistemas de archivos que podrían afectar el funcionamiento de la aplicación.

## Resultado

La ejecución del script generó correctamente los backups y reportes correspondientes:

```text
backups/
├── notes_app-20260827-105418.tar.gz
├── notes_app-20260827-112249.tar.gz
├── notes_app.tar.gz
└── reportes/
    ├── cpu-20260827-105418.txt
    ├── cpu-20260827-112249.txt
    ├── disco-20260827-105418.txt
    └── disco-20260827-112249.txt
```

---

# Paso 2 — Análisis Manual de Seguridad con OWASP ZAP

Se instaló y configuró **OWASP ZAP 2.17.0** junto con **Java 17**.

La aplicación fue ejecutada localmente utilizando:

```text
Frontend: http://localhost:8080
Backend:  http://localhost:3000/api
```

## Configuración del proxy

Durante la configuración inicial se detectó un conflicto entre el puerto utilizado por el frontend y el puerto que utilizaba ZAP como proxy.

El frontend utiliza:

```text
8080
```

Por este motivo, el proxy de OWASP ZAP fue configurado en:

```text
8082
```

De esta manera se evitó el conflicto de puertos y fue posible utilizar ZAP para interceptar y registrar las solicitudes realizadas hacia la aplicación.

## Manual Explore

Se utilizó la funcionalidad **Manual Explore** de OWASP ZAP para navegar por la aplicación desde el punto de vista de un usuario externo.

Durante la navegación se registraron solicitudes y respuestas HTTP, incluyendo solicitudes `GET`, que quedaron disponibles en el historial de ZAP.

La exploración permitió identificar diferentes alertas iniciales relacionadas con la configuración y seguridad de la aplicación.

Las alertas encontradas fueron documentadas mediante capturas de pantalla.

Las capturas forman parte del **informe PDF del TP13A**, presentado como evidencia del análisis realizado.

## Relación con DevSecOps

El análisis manual corresponde principalmente a la etapa **Probar (Test)** del enfoque DevSecOps.

El objetivo es detectar problemas de seguridad desde el exterior de la aplicación antes de avanzar hacia procesos de automatización y controles de seguridad más avanzados.

---

# Paso 3 — Confidencialidad y Principio de Privilegio Mínimo

Se configuró un usuario específico para las tareas de despliegue:

```text
devops-deploy
```

También se configuró el grupo:

```text
deploy-team
```

## Usuario de despliegue

Se verificó la existencia del usuario mediante:

```bash
id devops-deploy
```

El usuario pertenece al grupo:

```text
deploy-team
```

La pertenencia al grupo fue comprobada mediante:

```bash
getent group deploy-team
```

Resultado:

```text
deploy-team:x:1001:devops-deploy
```

## Ausencia de privilegios administrativos

Se verificó que el usuario `devops-deploy` no puede utilizar `sudo` mediante:

```bash
sudo -l -U devops-deploy
```

El resultado obtenido fue:

```text
User devops-deploy is not allowed to run sudo on debian.
```

Esto demuestra la aplicación del **principio de privilegio mínimo**, ya que el usuario destinado al despliegue no dispone de privilegios administrativos innecesarios.

## Protección del archivo de configuración

El archivo de configuración utilizado para la comprobación es:

```text
/opt/deploy-app/config/app.conf
```

Se configuró con los siguientes valores:

```text
Propietario: devops-deploy
Grupo: deploy-team
Permisos: 600
```

La configuración fue verificada mediante:

```bash
sudo stat -c '%U:%G %a %n' /opt/deploy-app/config/app.conf
```

Resultado:

```text
devops-deploy:deploy-team 600 /opt/deploy-app/config/app.conf
```

Los permisos `600` establecen lectura y escritura únicamente para el propietario, sin permisos para el grupo ni para otros usuarios.

Este control corresponde principalmente al pilar de **Confidencialidad**, ya que restringe el acceso al archivo de configuración.

---

# Paso 4 — Auditoría de la Tríada CIA

Se desarrolló el script:

```text
scripts/verificar-permisos.sh
```

El objetivo del script es verificar que los controles implementados durante los pasos anteriores se encuentren correctamente aplicados.

## Control de Integridad

El script comprueba que exista el backup:

```text
backups/notes_app.tar.gz
```

También verifica que el archivo no esté vacío.

La comprobación permite validar que existe una copia generada por el proceso de mantenimiento.

## Control de Confidencialidad

El script verifica los datos del archivo de configuración:

```text
/opt/deploy-app/config/app.conf
```

Se comprueba que:

* El propietario sea `devops-deploy`.
* El grupo sea `deploy-team`.
* Los permisos sean `600`.

Estos valores representan las condiciones esperadas para aplicar el principio de privilegio mínimo sobre el archivo.

## Resultado de la auditoría

La ejecución final del script produjo:

```text
[INTEGRIDAD]
OK: existe el backup /home/alumno/proyecto/aplicacion-full-stack/backups/notes_app.tar.gz

[CONFIDENCIALIDAD]
OK: propietario devops-deploy
OK: grupo deploy-team
OK: permisos 600

AUDITORIA CIA: TODOS LOS CONTROLES PASARON
```

El resultado demuestra que los controles de **Integridad** y **Confidencialidad** implementados fueron verificados correctamente.

---

# Relación con la Tríada CIA

| Pilar                | Implementación                                                                  | Evidencia                                                      |
| -------------------- | ------------------------------------------------------------------------------- | -------------------------------------------------------------- |
| **Confidencialidad** | Usuario `devops-deploy`, grupo `deploy-team` y permisos `600` sobre `app.conf`. | Salida de `stat`, comprobación de usuario y auditoría CIA.     |
| **Integridad**       | Backup comprimido con timestamp y copia de nombre fijo.                         | `backups/notes_app-*.tar.gz` y `backups/notes_app.tar.gz`.     |
| **Disponibilidad**   | Reportes de estado de CPU y espacio de disco.                                   | `backups/reportes/cpu-*.txt` y `backups/reportes/disco-*.txt`. |

---

# Relación con las etapas de DevSecOps

El TP13A trabaja principalmente sobre las primeras etapas del ciclo de DevSecOps.

## Planificar — Plan

Se definieron controles de seguridad relacionados con:

* Confidencialidad.
* Integridad.
* Disponibilidad.
* Principio de privilegio mínimo.

También se establecieron condiciones para los usuarios y archivos utilizados durante el despliegue.

## Probar — Test

Se realizó un análisis manual de la aplicación mediante **OWASP ZAP**, utilizando la funcionalidad **Manual Explore**.

La actividad permitió observar el comportamiento de la aplicación desde el exterior e identificar alertas iniciales de seguridad.

---

# Estructura del proyecto

Los archivos desarrollados específicamente para el TP13A son:

```text
aplicacion-full-stack/
├── scripts/
│   ├── sistema.sh
│   └── verificar-permisos.sh
│
├── backups/
│   ├── notes_app-*.tar.gz
│   ├── notes_app.tar.gz
│   └── reportes/
│       ├── cpu-*.txt
│       └── disco-*.txt
│
├── README.md
└── README-TP13A.md
```

El informe correspondiente al análisis de OWASP ZAP se presenta mediante un archivo PDF independiente que contiene las capturas de pantalla de las alertas encontradas.

---

# Entregables del TP13A

## 1. Script `sistema.sh`

Ubicación:

```text
scripts/sistema.sh
```

Incluye:

* Backup de la aplicación con timestamp.
* Backup con nombre fijo para la auditoría.
* Reporte de CPU.
* Reporte de disco.
* Uso de `set -euo pipefail`.

## 2. Reporte de OWASP ZAP

Se presenta mediante el informe PDF correspondiente.

Incluye:

* Configuración de OWASP ZAP.
* Análisis mediante **Manual Explore**.
* Solicitudes y respuestas observadas.
* Alertas iniciales encontradas.
* Capturas de pantalla como evidencia.

## 3. Script e informe de auditoría

Script:

```text
scripts/verificar-permisos.sh
```

Comprueba:

* Existencia del backup.
* Propietario del archivo de configuración.
* Grupo del archivo.
* Permisos `600`.
* Cumplimiento del principio de privilegio mínimo.

Resultado final:

```text
AUDITORIA CIA: TODOS LOS CONTROLES PASARON
```

## 4. README-TP13A.md

Este documento describe:

* Las tareas realizadas.
* La implementación de los scripts.
* La configuración de seguridad.
* El análisis mediante OWASP ZAP.
* La auditoría de los controles.
* La relación entre las tareas técnicas y la Tríada CIA.
* Las evidencias obtenidas durante el desarrollo.

---
