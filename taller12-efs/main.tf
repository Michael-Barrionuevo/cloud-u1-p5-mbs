
# Configuracion del proovedor AWS
provider "aws" {
  region = var.region 
  

}

# creamos el security group
resource "aws_security_group" "mi-sg-efs-instancias-14" {

  name        = "mi-security-group-terraform-efs-instancias"                   # nombre del security group
  description = "Security group para mi instancia de Terraform" # descripcion del security group
  vpc_id      = "vpc-0b84169fb60e13145"                                              # ID de la VPC donde se creara el security group 


}

# creamos el security group
resource "aws_security_group" "mi-sg-efs-14" {

  name        = "mi-security-group-terraform-efs"                   # nombre del security group
  description = "Security group para mi instancia de Terraform" # descripcion del security group
  vpc_id      = "vpc-0b84169fb60e13145"                                              # ID de la VPC donde se creara el security group 
  
}

# reglas SG Instancias
# Entrada
# entrada SSH
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_instancias-14" {
security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
ip_protocol = "tcp"
from_port = 22
to_port = 22
cidr_ipv4= "0.0.0.0/0"
}

# Salida
# Salida a EFS 2049
resource "aws_vpc_security_group_egress_rule" "salida_efs-14" {
  security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
  ip_protocol       = "tcp"
  from_port         = 2049
  to_port           = 2049
  # Destino
  referenced_security_group_id = aws_security_group.mi-sg-efs-14.id
}

# Salida a Internet all traffic
resource "aws_vpc_security_group_egress_rule" "salida_internet-14" {
  security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
  ip_protocol       = "-1"
  # Destino
  cidr_ipv4         = "0.0.0.0/0"
}



# Reglas SG EFS
# Entrada
# Regla entrada EFS 2049
resource "aws_vpc_security_group_ingress_rule" "entrada_efs-14" {
  security_group_id = aws_security_group.mi-sg-efs-14.id
  ip_protocol       = "tcp"
  from_port         = 2049
  to_port           = 2049
  #Origen
  referenced_security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
}

# Salida
#  No se requiere reglas de salida


# Creamos el sistema de archivos EFS
resource "aws_efs_file_system" "efs-taller12-14" {
  creation_token = "mi-efs-taller12-14"

  tags = {
    Name = "mi-efs-taller14"
  }
}

# Creamos el punto de montaje (Mount Target) en una subred de tu VPC
resource "aws_efs_mount_target" "mount-target-efs-14" {
  file_system_id  = aws_efs_file_system.efs-taller12-14.id
  subnet_id       = "subnet-02851ef213fc9fa22" # Pon aquí el ID de tu subred en us-east-1d
  security_groups = [aws_security_group.mi-sg-efs-14.id]
}

# Creamos las instancias EC2 usando tus variables
resource "aws_instance" "instancias-efs-14" {
  count                  = var.cantidad_instancias
  ami                    = var.ami_id
  instance_type          = var.tipo_instancia
  key_name               = var.nombre_llave
  subnet_id              = "subnet-02851ef213fc9fa22" # Usa la misma subred que el mount target
  vpc_security_group_ids = [aws_security_group.mi-sg-efs-instancias-14.id]

  tags = {
    Name = "instancia-efs-mb-${count.index + 1}"
  }

  depends_on = [aws_efs_mount_target.mount-target-efs-14]
}