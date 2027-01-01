PROJECT_ID := project-cc2117db-f53e-4a19-a44
REGION     := asia-southeast1
REPO       := ticket-repo
SERVICE    := ticket-app
APP_DIR    := app
IMAGE      := $(REGION)-docker.pkg.dev/$(PROJECT_ID)/$(REPO)/$(SERVICE):latest
COMMIT_SHA := $(shell git rev-parse --short HEAD)

.PHONY: build run deploy tf-apply

build:
	docker build -t $(IMAGE) ./$(APP_DIR)

run:
	docker run --rm -p 8080:8080 --env-file .env $(IMAGE)

deploy:
	gcloud builds submit --config cloudbuild.yaml --project $(PROJECT_ID) --substitutions=COMMIT_SHA=$(COMMIT_SHA) .

tf-apply:
	cd terraform && terraform init && terraform apply
