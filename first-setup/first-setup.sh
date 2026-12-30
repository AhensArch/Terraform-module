#!/bin/bash

GITHUB_REPO="AhensArch/Terraform-module"

# 1. Detect sandbox Resource Group, Subscription, and Tenant ID
export RG_NAME=$(az group list --query "[0].name" -o tsv)
export SUBSCRIPTION_ID=$(az account show --query id -o tsv)
export TENANT_ID=$(az account show --query tenantId -o tsv)
export APP_ID=$(az role assignment list -g "$RG_NAME" --include-inherited --query "[?principalType=='ServicePrincipal'].principalName" -o tsv | head -n 1)
export LOCATION="eastus"

# 2. Reuse the existing sttfstate storage account (or create one if none exists)
EXISTING_SA=$(az storage account list -g "$RG_NAME" --query "[?starts_with(name, 'sttfstate')].name" -o tsv | head -n 1)


if [ -n "$EXISTING_SA" ]; then
  export SA_TFSTATE="$EXISTING_SA"
  echo "Reusing existing Storage Account: $SA_TFSTATE"
else
  export SA_TFSTATE="sttfstate$(openssl rand -hex 4)"
  echo "Creating new Storage Account: $SA_TFSTATE"
  az storage account create \
    -n "$SA_TFSTATE" \
    -g "$RG_NAME" \
    -l "$LOCATION" \
    --sku Standard_LRS \
    --allow-blob-public-access false
fi

# 3. Get Storage Account Key & Ensure 'tfstate' container exists
export SA_KEY=$(az storage account keys list -g "$RG_NAME" -n "$SA_TFSTATE" --query "[0].value" -o tsv)

az storage container create \
  -n "tfstate" \
  --account-name "$SA_TFSTATE" \
  --account-key "$SA_KEY" > /dev/null

# 4. Get Short-Lived Azure Access Token for Terraform
export ACCESS_TOKEN=$(az account get-access-token --query accessToken -o tsv)

echo "SANDBOX_RG_NAME: $RG_NAME"
echo "TFSTATE_STORAGE_ACCOUNT: $SA_TFSTATE"
echo "TFSTATE_ACCESS_KEY: $SA_KEY"
echo "ARM_SUBSCRIPTION_ID: $SUBSCRIPTION_ID"
echo "ARM_TENANT_ID: $TENANT_ID"
echo "ARM_CLIENT_ID: $APP_ID"
echo "ARM_ACCESS_TOKEN: $ACCESS_TOKEN"
echo "ARM_CLIENT_SECRET: $ARM_CLIENT_SECRET"

# 5. Push secrets to GitHub Repository
echo "Uploading secrets to $GITHUB_REPO..."

gh secret set SANDBOX_RG_NAME --body "$RG_NAME" --repo "$GITHUB_REPO"
gh secret set TFSTATE_STORAGE_ACCOUNT --body "$SA_TFSTATE" --repo "$GITHUB_REPO"
gh secret set TFSTATE_ACCESS_KEY --body "$SA_KEY" --repo "$GITHUB_REPO"
gh secret set ARM_SUBSCRIPTION_ID --body "$SUBSCRIPTION_ID" --repo "$GITHUB_REPO"
gh secret set ARM_TENANT_ID --body "$TENANT_ID" --repo "$GITHUB_REPO"
gh secret set ARM_CLIENT_ID --body "$APP_ID" --repo "$GITHUB_REPO"
gh secret set ARM_ACCESS_TOKEN --body "$ACCESS_TOKEN" --repo "$GITHUB_REPO"

echo "Done! All sandbox-compatible secrets uploaded."
