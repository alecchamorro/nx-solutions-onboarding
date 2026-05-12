\[cite\_start]Este proyecto automatiza el aprovisionamiento de identidades en Microsoft Entra ID para la nueva unidad de negocios de NX Solutions, cumpliendo con los requisitos del Desafío Técnico de Cybersecurity Analyst\[cite: 1, 4, 7].



\## Entorno de Laboratorio

Para la resolución de este desafío, se ha desplegado un \*\*entorno de laboratorio controlado (Tenant de pruebas)\*\*. Esto permite validar la automatización y el flujo de permisos de Microsoft Graph de forma segura



Nota de Seguridad: Las credenciales expuestas en este README (TENANT\_ID, CLIENT\_ID, CLIENT\_SECRET) corresponden exclusivamente a este entorno de laboratorio, creado para el desafío. En un entorno productivo real, estas variables nunca estarían hardcodeadas en el repositorio — se gestionarían mediante un archivo .env excluido por .gitignore, o un gestor de secretos como Azure Key Vault.



\## Requisitos Previos



1\. \*\*PowerShell 7+\*\* (Recomendado) o Windows PowerShell.

2\. \*\*Módulos de Microsoft Graph\*\*:

&#x20;  Ejecuta estos comandos como Administrador si no los tienes:

&#x20;  ```powershell

&#x20;  Install-Module Microsoft.Graph.Authentication -Scope CurrentUser

&#x20;  Install-Module Microsoft.Graph.Users -Scope CurrentUser

App Registration en Azure:Tipo de permiso: Aplicación (Application Permissions).  Permiso específico: User.ReadWrite.All.Estado: Concedido (Consentimiento del administrador otorgado).Configuración de Variables de EntornoEl script utiliza un archivo .env para manejar las credenciales de forma segura. El archivo debe estar en la raíz del proyecto con el siguiente formato:  Ini, TOMLTENANT\_ID=c27e5fc9-f5c4-404c-ae14-ab1dff79e284

CLIENT\_ID=617548f0-f5f9-47df-a89b-3169b6bd29f2

CLIENT\_SECRET=PBT8Q\~V4ZHLtNADT8ODBQkOSjycaO\_t-ebpKHb00

DOMAIN\_NAME=Cchamorroalejandrohotmail.onmicrosoft.com

Lógica del ScriptEl script provisioning.ps1 cumple con los siguientes requerimientos técnicos:  Autenticación: Uso de Client Credentials Flow.  Validación de Existencia: Verifica si el UPN ya existe para evitar errores 409 (Conflict).  Atributos de Identidad: Crea los usuarios con displayName, userPrincipalName, jobTitle y department.  Seguridad de Acceso: Genera contraseñas temporales robustas con cambio de clave obligatorio en el primer inicio de sesión.EjecuciónPara iniciar la automatización, sitúate en la carpeta del proyecto y ejecuta:PowerShell.\\provisioning.ps1

Desarrollado para el proceso de selección de NX Solutions

