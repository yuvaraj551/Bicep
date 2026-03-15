param location string
param kvName string
param lawName string

module kv '../modules/keyvault.bicep' = {
  name: 'kvDeployment'
  params: {
    name: kvName
    location: location
  }
}

module law '../modules/loganalytics.bicep' = {
  name: 'lawDeployment'
  params: {
    name: lawName
    location: location
  }
}