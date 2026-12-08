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

//Reglas de entrada para los EC2
//Los EC2 deben poder tener conexion via SSH puerto 22
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_instancias" {
  security_group_id = aws_security_group.mi_sg_ec2.id
  ip_protocol = "tcp"
  from_port = 22
  to_port = 22
  cidr_ipv4 = "0.0.0.0/0"
  
}

//Los EC2 deben poder ser accesibles por el balanceador de carga
resource "aws_vpc_security_group_ingress_rule" "entrada_balanceador" {
  security_group_id = aws_security_group.mi_sg_ec2.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
  referenced_security_group_id = aws_security_group.mi_sg_elb.id
}
//Reglas de salida para los EC2
//Los ec2 necesitan conectarse a internet para descargar cosas como actualizaciones

resource "aws_vpc_security_group_egress_rule" "salida_internet" {
  security_group_id = aws_security_group.mi_sg_ec2.id
  ip_protocol = "-1"
  cidr_ipv4 = "0.0.0.0/0"
  
}
//Reglas de esntrada para el elb

resource "aws_vpc_security_group_ingress_rule" "entrada_elb" {
  security_group_id = aws_security_group.mi_sg_elb.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
  cidr_ipv4 = "0.0.0.0/0"
  
  
  
}

//Reglas de salida para el elb

resource "aws_vpc_security_group_egress_rule" "salida_elb" {
  security_group_id = aws_security_group.mi_sg_elb.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
  referenced_security_group_id = aws_security_group.mi_sg_ec2.id


  
}

//aprovisionamos las 3 instancias y les asociamos su sg
resource "aws_instance" "instancias_ec2" {
  ami = "ami-09bf9dfeeb1e9adbc"
  instance_type = "t3.medium"
  key_name = "mi-primera-llave-mb"
  count = 3
  //asignamos el sg
  vpc_security_group_ids = [aws_security_group.mi_sg_ec2.id]
  tags = {
    Name = "instancia-elb${count.index+1}"
  }

  
}