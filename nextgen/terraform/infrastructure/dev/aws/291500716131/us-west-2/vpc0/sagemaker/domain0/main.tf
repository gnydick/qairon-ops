resource "aws_iam_role" "execution-role0" {
  name               = "AmazonSageMaker-ExecutionRole-20230705T141024"
  path               = "/service-role/"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "sagemaker.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_policy" "execution-role-policy" {
  name   = "AmazonSageMaker-ExecutionPolicy-20230705T141024"
  path   = "/service-role/"
  policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Action": [
                "s3:ListBucket"
            ],
            "Effect": "Allow",
            "Resource": [
                "arn:aws:s3:::SageMaker"
            ]
        },
        {
            "Action": [
                "s3:GetObject",
                "s3:PutObject",
                "s3:DeleteObject"
            ],
            "Effect": "Allow",
            "Resource": [
                "arn:aws:s3:::SageMaker/*"
            ]
        }
    ]
}
EOF
}


resource "aws_iam_role_policy_attachment" "execution-role0-policy-attachment" {
  policy_arn = aws_iam_policy.execution-role-policy.arn
  role       = aws_iam_role.execution-role0.name
}

resource "aws_iam_role_policy_attachment" "execution-role0-amazonsagemakercanvasaiservicesaccess" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSageMakerCanvasAIServicesAccess"
  role       = aws_iam_role.execution-role0.name
}

resource "aws_iam_role_policy_attachment" "execution-role0-amazonsagemakercanvasfullaccess" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSageMakerCanvasFullAccess"
  role       = aws_iam_role.execution-role0.name
}

resource "aws_iam_role_policy_attachment" "execution-role0-amazonsagemakerfullaccess" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSageMakerFullAccess"
  role       = aws_iam_role.execution-role0.name
}

resource "aws_sagemaker_domain" "domain0" {
  lifecycle {
    create_before_destroy = true
  }
  auth_mode   = "IAM"
  domain_name = "domain0"
  vpc_id      = local.vpc_id
  subnet_ids  = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["sage_domain"]
  default_user_settings {
    execution_role = aws_iam_role.execution-role0.arn
  }
  default_space_settings {
    execution_role = aws_iam_role.execution-role0.arn
  }
}

resource "aws_sagemaker_user_profile" "userprofile0" {
  domain_id         = aws_sagemaker_domain.domain0.id
  user_profile_name = "userprofile0"
}

resource "aws_sagemaker_space" "space0" {
  domain_id  = aws_sagemaker_domain.domain0.id
  space_name = "space0"
  space_settings {}
}


resource "aws_sagemaker_app" "jupyter-server" {
  app_name          = "jupyter-server"
  app_type          = "JupyterServer"
  domain_id         = aws_sagemaker_domain.domain0.id
  user_profile_name = aws_sagemaker_user_profile.userprofile0.user_profile_name
}

resource "aws_sagemaker_app" "tensor-board" {
  app_name          = "tensor-board"
  app_type          = "TensorBoard"
  domain_id         = aws_sagemaker_domain.domain0.id
  user_profile_name = aws_sagemaker_user_profile.userprofile0.user_profile_name
}

resource "aws_sagemaker_app" "kernel-gateway" {
  count             = 0
  app_name          = "kernel-gateway"
  app_type          = "KernelGateway"
  domain_id         = aws_sagemaker_domain.domain0.id
  user_profile_name = aws_sagemaker_user_profile.userprofile0.user_profile_name
}

resource "aws_sagemaker_app" "r-studio-server-pro" {
  count             = 0
  app_name          = "r-studio-server-pro"
  app_type          = "RStudioServerPro"
  domain_id         = aws_sagemaker_domain.domain0.id
  user_profile_name = aws_sagemaker_user_profile.userprofile0.user_profile_name
}

resource "aws_sagemaker_app" "r-session-gateway" {
  count             = 0
  app_name          = "r-session-gateway"
  app_type          = "RSessionGateway"
  domain_id         = aws_sagemaker_domain.domain0.id
  user_profile_name = aws_sagemaker_user_profile.userprofile0.user_profile_name
}


resource "aws_sagemaker_app" "jupyter-server-in-space0" {
  app_name   = "jupyter-server"
  app_type   = "JupyterServer"
  domain_id  = aws_sagemaker_domain.domain0.id
  space_name = aws_sagemaker_space.space0.space_name
}

resource "aws_sagemaker_app" "tensor-board-in-space0" {
  app_name   = "tensor-board"
  app_type   = "TensorBoard"
  domain_id  = aws_sagemaker_domain.domain0.id
  space_name = aws_sagemaker_space.space0.space_name
}
