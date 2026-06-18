terraform {
  backend "s3" {
    bucket         = "terraform-state-cloudlab-cedric-681837897857-eu-north-1-an"
    key            = "cloud-lab/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
