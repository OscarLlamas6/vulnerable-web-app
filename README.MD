# Una aplicación vulnerable para aplicar seguridad

### Cómo Desplegar aplicación Docker NodeJS en Heroku de forma local

Pasos:

Forkear el Repo


### Ahora vamos a Heroku

Crear cuenta, logearse y descargar heroku cli  https://id.heroku.com/

Luego en la terminal logearse

```
 heroku login
```
Login en heroku container
```
heroku container:login
```
Crear target de la aplicacion
```
heroku create <YOUR_APP_NAME>
```
Conectar git local en remote heroku
```
heroku git:remote -a <YOUR_APP_NAME>
```
Build la imagen y push el container en Registry Heroku
```
heroku container:push web
```
Ejecute la image en la aplicacion
```
heroku container:release web
```
Verificar aplicacion node en el navegador
```
heroku open
```
Verificar Logs
```
heroku logs --tail
```

### Habilitar Api Key en Heroku para integrar con Github Actions

```
Desde la plataforma Heroku ir a -> Account setting y buscar ApliKey
```

### Para Desplegar la aplicacion desde Github Action , se tiene un template base en .github/worflows/deploy.yml

Donde se tiene que remplazar los siguientes datos

```
          heroku_api_key: ${{secrets.HEROKU_API_KEY}}
          heroku_app_name: "app-vulnerable2022" #Nombre de la app, creado anteriormente
          heroku_email: "xxx@gmail.com"
          remote_branch: "master"
          usedocker: true
```
Ahora tienen que integrar herramientas de seguridad dentro del CICD

### Manos a la Obra


---

# Despliegue en Google Cloud Run

Reemplaza al flujo de Heroku descrito arriba. La infraestructura se crea con Terraform
(`infra/`) y GitHub Actions solo construye y despliega. No hay llaves ni GitHub Secrets:
la autenticación usa Workload Identity Federation.

```
infra/bootstrap/    APIs y bucket del estado remoto (estado local)
infra/platform/     Artifact Registry, Cloud Run, service accounts, IAM, WIF
.github/workflows/  deploy.yml (push a master) y ci.yml (pull requests)
scripts/            hooks de git y pruebas contra fuga de secretos
```

## 0. Entorno local
Requisitos: `git`, `gh`, `gcloud`, `terraform` (>= 1.9), `python3`.
```bash
./scripts/setup-dev.sh            # instala los hooks y escanea el repositorio
./scripts/test-secret-hooks.sh    # comprueba que se bloquean secretos falsos
```

## 1. Autenticación
```bash
gh auth login
gcloud auth application-default login   # credenciales que usa Terraform
```

## 2. Bootstrap
```bash
cd infra/bootstrap
cp terraform.tfvars.example terraform.tfvars   # editar; no se versiona
terraform init
terraform apply
```

## 3. Plataforma
```bash
cd ../platform
cp terraform.tfvars.example terraform.tfvars   # editar
terraform init -backend-config="bucket=<project_id>-vwa-tfstate"
terraform apply
```

## 4. Variables del repositorio
```bash
REPO=<owner>/<repo>
gh variable set GCP_PROJECT_ID           --repo $REPO --body "<project_id>"
gh variable set GCP_REGION               --repo $REPO --body "us-central1"
gh variable set SERVICE_NAME             --repo $REPO --body "<service_name>"
gh variable set WIF_PROVIDER             --repo $REPO --body "$(terraform output -raw wif_provider)"
gh variable set DEPLOYER_SERVICE_ACCOUNT --repo $REPO --body "$(terraform output -raw deployer_service_account)"
gh variable set AR_REPO                  --repo $REPO --body "$(terraform output -raw artifact_registry_repo)"
```

## 5. Desplegar
```bash
gh workflow run deploy.yml --repo $REPO --ref master
```

## Destruir todo
Desde la raíz del repositorio. Primero la plataforma y después el bootstrap.
```bash
terraform -chdir=infra/platform destroy
terraform -chdir=infra/bootstrap destroy
```
Las APIs quedan habilitadas a propósito. El bootstrap guarda su estado en
`infra/bootstrap/terraform.tfstate` (local, no versionado): no lo borres antes de destruir.

**Volver a crear en menos de 30 días:** GCP reserva el ID del pool de identidad borrado.
Agrega `wif_pool_id = "github-2"` en `infra/platform/terraform.tfvars` y actualiza `WIF_PROVIDER`.
