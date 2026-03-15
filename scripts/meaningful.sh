#!/usr/bin/env bash
set -euo pipefail

TENANT=$AZURE_RM_TENANTID

# Tenant → API Mapping
case "$TENANT" in

7dabbfe5-826f-4410-979d-da6d8b1b2a89)

CLIENT_ID="a21ba394-3944-4044-906f-f9f2a60be1e1"
TOKEN_URL="https://login.chinacloudapi.cn/$TENANT/oauth2/token"
MEANINGFUL_URL="https://prod.p.api.ey.com/meaningful/api/provider/azurechina/meaning/resource"

;;

*)

echo "Unsupported tenant"
exit 1

;;

esac

PRODUCT=${var_deploymentId:0:3}
PROJECT=${var_deploymentId:3:3}

RESOURCE_TYPES=("RSG" "KV" "LAW")

# Get Azure AD token
TOKEN=$(curl -s -X POST "$TOKEN_URL" -H "Content-Type: application/x-www-form-urlencoded" -d "grant_type=client_credentials" -d "client_id=$CLIENT_ID" -d "client_secret=$var_mnfClientSecret" -d "scope=api://meaningful/.default" | jq -r '.access_token')

echo "Token acquired"

# Build JSON resources array
JSON_RESOURCES=""
for TYPE in "${RESOURCE_TYPES[@]}"
do
JSON_RESOURCES="$JSON_RESOURCES{\"resourceTypeName\":\"$TYPE\"},"
done

JSON_RESOURCES="[${JSON_RESOURCES%,}]"

BODY=$(cat <<EOF
{
"productName":"$PRODUCT",
"projectName":"$PROJECT",
"regionName":"$var_location",
"environmentName":"$var_environment",
"resources": $JSON_RESOURCES
}
EOF
)

# Call Meaningful API
RESPONSE=$(curl -s -X POST "$MEANINGFUL_URL" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" -d "$BODY")

RG_NAME=$(echo $RESPONSE | jq -r '.[0].name')
KV_NAME=$(echo $RESPONSE | jq -r '.[1].name')
LAW_NAME=$(echo $RESPONSE | jq -r '.[2].name')

echo "Generated Names:"
echo $RG_NAME
echo $KV_NAME
echo $LAW_NAME

echo "RG_NAME=$RG_NAME" >> $GITHUB_ENV
echo "KV_NAME=$KV_NAME" >> $GITHUB_ENV
echo "LAW_NAME=$LAW_NAME" >> $GITHUB_ENV