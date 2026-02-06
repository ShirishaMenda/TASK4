resource "tls_private_key" "generated" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "this" {
  key_name   = var.key_name
  public_key = tls_private_key.generated.public_key_openssh
}

resource "local_file" "private_key_pem" {
  content         = tls_private_key.generated.private_key_pem
  filename        = "${var.key_name}.pem"
  file_permission = "0400"
}

resource "aws_instance" "strapi" {
  ami                    = "ami-0ff5003538b60d5ec" # AL2 latest in many regions
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private[0].id
  #subnet_id = aws_subnet.public[0].id
#associate_public_ip_address = true

  vpc_security_group_ids = [aws_security_group.ec2_sg.id]
  key_name               = aws_key_pair.this.key_name
  #iam_instance_profile = aws_iam_instance_profile.ec2_profile.name
  iam_instance_profile = aws_iam_instance_profile.ec2_ssm.name

  user_data = file("${path.module}/user_data.sh")

  tags = {
    Name = "${var.project}-${var.environment}-strapi"
  }
}

resource "aws_lb_target_group_attachment" "attach" {
  target_group_arn = aws_lb_target_group.tg.arn
  target_id        = aws_instance.strapi.id
  port             = var.strapi_port
}
