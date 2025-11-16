terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Провайдер для акаунта 000000000000 (основний акаунт)
provider "aws" {
  region  = "eu-central-1" # Регіон за замовчуванням
  profile = "account-000"  # Ім'я AWS CLI профілю для акаунта 000000000000
}

# Провайдер для акаунта 1111111111 (другий акаунт)
provider "aws" {
  alias   = "acc_111"
  region  = "eu-central-1" # Можна змінити, якщо інший регіон
  profile = "account-111"  # Ім'я AWS CLI профілю для акаунта 1111111111
}
