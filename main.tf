# Deploy the regional Hub-and-Spoke architecture in Tokyo.
module "tokyo" {
  # Reuse the regional infrastructure child module.
  source = "./modules/regional-hub-spoke"

  # Pass the default Tokyo AWS provider to the child module.
  providers = {
    aws = aws
  }

  # Region name used for resource naming.
  region_name = "tokyo"

  # Define non-overlapping CIDR blocks for the three VPCs.
  vpc_cidrs = {
    hub    = "10.20.0.0/16"
    spoke1 = "10.21.0.0/16"
    spoke2 = "10.22.0.0/16"
  }
}

# Deploy the same regional architecture in Singapore.
module "singapore" {
  source = "./modules/regional-hub-spoke"

  # Pass the Singapore AWS provider to the child module.
  providers = {
    aws = aws.singapore
  }

  region_name = "singapore"

  # Define non-overlapping CIDR blocks for Singapore.
  vpc_cidrs = {
    hub    = "10.10.0.0/16"
    spoke1 = "10.11.0.0/16"
    spoke2 = "10.12.0.0/16"
  }
}

# Deploy the same regional architecture in Ireland.
module "ireland" {
  source = "./modules/regional-hub-spoke"

  # Pass the Ireland AWS provider to the child module.
  providers = {
    aws = aws.ireland
  }

  region_name = "ireland"

  # Define non-overlapping CIDR blocks for Ireland.
  vpc_cidrs = {
    hub    = "10.30.0.0/16"
    spoke1 = "10.31.0.0/16"
    spoke2 = "10.32.0.0/16"
  }
}