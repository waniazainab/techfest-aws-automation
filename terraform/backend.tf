terraform {
  backend "s3" {
    bucket = "wania-techfest-tfstate-2026"
    key    = "techfest/terraform.tfstate"
    region = "ap-south-1"
  }
}
