provider "aws"{
    region = "us-east-1"
}

// creamos el security group EC2
resource "aws_security_group" "mi-sg-ec2" {

  name        = "mi-security-group-terraform-ec2"                   # nombre del security group
  description = "Security group para mi instancia de Terraform" # descripcion del security group
  vpc_id      = "vpc-0b84169fb60e13145"                                              # ID de la VPC donde se creara el security group   
}

// creamos el security group ELB
resource "aws_security_group" "mi-sg-elb" {

  name        = "mi-security-group-terraform-elb"                   # nombre del security group
  description = "Security group para mi instancia de Terraform" # descripcion del security group
  vpc_id      = "vpc-0b84169fb60e13145"                                              # ID de la VPC donde se creara el security group   
}