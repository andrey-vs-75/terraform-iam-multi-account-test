############################
# ЕТАП 3 — РОЛЬ roleC В АКАУНТІ 1111111111
############################

# Trust policy для roleC — дозволяємо assume з roleB з іншого акаунта
data "aws_iam_policy_document" "roleC_assume" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRole",
    ]

    principals {
      type = "AWS"

      identifiers = [
        "arn:aws:iam::000000000000:role/roleB"
      ]
    }
  }
}

# Політика для roleC — доступ до S3 бакета aws-test-bucket
data "aws_iam_policy_document" "roleC_policy" {
  # Операції на рівні бакета
  statement {
    sid    = "BucketLevel"
    effect = "Allow"

    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]

    resources = [
      "arn:aws:s3:::aws-test-bucket"
    ]
  }

  # Операції на рівні об'єктів у бакеті
  statement {
    sid    = "ObjectLevel"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]

    resources = [
      "arn:aws:s3:::aws-test-bucket/*"
    ]
  }
}

# Роль roleC в акаунті 1111111111
resource "aws_iam_role" "roleC" {
  provider           = aws.acc_111
  name               = "roleC"
  assume_role_policy = data.aws_iam_policy_document.roleC_assume.json
}

# Inline policy для roleC
resource "aws_iam_role_policy" "roleC_inline" {
  provider = aws.acc_111
  name     = "roleC-policy"
  role     = aws_iam_role.roleC.id
  policy   = data.aws_iam_policy_document.roleC_policy.json
}
