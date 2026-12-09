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

/**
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
  ami = "ami-000d209a4fc9822c4"
  instance_type = "t3.medium"
  key_name = "mi-primera-llave-mb"
  count = 3
  //asignamos el sg
  vpc_security_group_ids = [aws_security_group.mi_sg_ec2.id]
  tags = {
    Name = "instancia-elb${count.index+1}"
  }

  
}

**/

// Reglas de entrada para el EC2
// regla de entrada HTTP
resource "aws_vpc_security_group_ingress_rule" "http_ingress_ec2" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
// regla de entrada SSH opcional
}
// Reglas de salida para el EC2
// regla de salida a internet
resource "aws_vpc_security_group_egress_rule" "internet_egress_ec2" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol = "-1"
  cidr_ipv4 = "0.0.0.0/0"

}

// Reglas de entrada para el ELB
// regla de entrada HTTP
resource "aws_vpc_security_group_ingress_rule" "http_ingress_elb" {
  security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
  cidr_ipv4 = "0.0.0.0/0"
}

// Reglas de salida para el ELB
// regla de salida a HTTP hacia el SG EC2
resource "aws_vpc_security_group_egress_rule" "http_egress_elb" {
  security_group_id = aws_security_group.mi-sg-elb.id
  referenced_security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
}

// Creacion de las 3 instancias EC2
resource "aws_instance" "mi-instancia-ec2" {
  count                       = 3
  ami                         = "ami-000d209a4fc9822c4"
  instance_type               = "t2.micro"
  key_name                    = "mi-primera-llave-mb"
  vpc_security_group_ids      = [aws_security_group.mi-sg-ec2.id]
  user_data_replace_on_change = true
  depends_on                  = [aws_vpc_security_group_egress_rule.internet_egress_ec2]

  user_data = <<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y httpd
    systemctl enable --now httpd

    IP=$(hostname -I)
    USUARIO=$(whoami)
    HOSTNAME=$(hostname)
    FECHA=$(date)

    cat > /var/www/html/index.html <<HTML
    <!DOCTYPE html>
    <html lang="es">
    <head>
    <meta charset="UTF-8">
    <title>Mi primera instancia EC2</title>
    </head>
    <body>
    <h1>Bienvenidos a AWS</h1>
    <h1>IP: $IP</h1>
    <h1>Usuario: $USUARIO</h1>
    <h1>Hostname: $HOSTNAME</h1>
    <h1>Fecha: $FECHA</h1>
    </body>
    </html>
    HTML
  EOF

  tags = {
    Name = "mi-instancia-ec2-${count.index + 1}"
  }
}

// Creacion del ALB
resource "aws_lb" "mi-alb" {
  name               = "mi-alb-terraform"
  //false para que sea publico y true para que sea privado
  internal           = false
  load_balancer_type = "application"
  ip_address_type = "ipv4"
  security_groups    = [aws_security_group.mi-sg-elb.id]
  subnets            = ["subnet-02461ae1724ccdaa5", "subnet-02851ef213fc9fa22", "subnet-0cbb30c8c9993816a", "subnet-01ba48e0623ab73b4", "subnet-085125de1deca47a7", "subnet-0565b042d93a9964a"] # subnets publicas del vpc

tags = {
  Name = "mi-alb-terraform"
}

}


// Creacion del target group
resource "aws_lb_target_group" "mi-target-group" {
  name     = "mi-target-group-terraform"
  port     = 80 # protocolo con el que se comunicara con las instancias
  protocol = "HTTP"
  protocol_version = "HTTP1"
  target_type = "instance" // tipo de target, puede ser instance, ip o lambda
  vpc_id = "vpc-0b84169fb60e13145" # vpc donde se encuentran las instancias
  load_balancing_algorithm_type = "round_robin" # algoritmo de balanceo de carga
  // health check
  health_check {
    // habilitar el health check 
    enabled = true
    // protocolo del health check
    protocol = "HTTP"
    port = 80
    path = "/"
    interval = 30
    timeout = 5 // tiempo de espera para el health check
      healthy_threshold = 2 // numero de respuestas exitosas para considerar la instancia como saludable
      unhealthy_threshold = 2 // numero de respuestas fallidas para considerar la instancia como no saludable
    matcher = "200"
}
tags = {
  Name = "mi-target-group-terraform"
}
}

// Asociacion de las instancias al target group
resource "aws_lb_target_group_attachment" "mi-target-group-attachment" {
  count = 3
  // identificador arn del target group 
  target_group_arn = aws_lb_target_group.mi-target-group.arn // identificador del target group

  // identificador de la instancia ec2 que se va a asociar al target group
  target_id = aws_instance.mi-instancia-ec2[count.index].id
  // puerto donde estan escuchando las instancias
  port = 80
}

// creacion del listener del ALB
resource "aws_lb_listener" "mi-listener" {
  // identificador arn del ALB asociado al listener
  load_balancer_arn = aws_lb.mi-alb.arn
  // puerto donde escuchara el listener
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.mi-target-group.arn
  }
}