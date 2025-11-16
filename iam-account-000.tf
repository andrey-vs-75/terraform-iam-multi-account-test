############################
# ЕТАП 1 — ГРУПИ ТА КОРИСТУВАЧІ
############################

# Група group1 — лише користувачі з CLI доступом
resource "aws_iam_group" "group1" {
  name = "group1"
}

# Група group2 — повноцінні користувачі (консоль + CLI)
resource "aws_iam_group" "group2" {
  name = "group2"
}

# Користувачі для group1 (тільки CLI, без паролів до консолі)
resource "aws_iam_user" "engine" {
  name = "engine"
}

resource "aws_iam_user" "ci" {
  name = "ci"
}

# Користувачі для group2 (повноцінні користувачі)
# Пробіли в іменах не допускаються, тому використовуємо крапку в username
resource "aws_iam_user" "denys_platon" {
  name = "denys.platon"
}

resource "aws_iam_user" "ivan_petrenko" {
  name = "ivan.petrenko"
}

# Прив'язка користувачів до group1
resource "aws_iam_group_membership" "group1_members" {
  name = "group1-members"

  users = [
    aws_iam_user.engine.name,
    aws_iam_user.ci.name
  ]

  group = aws_iam_group.group1.name
}

# Прив'язка користувачів до group2
resource "aws_iam_group_membership" "group2_members" {
  name = "group2-members"

  users = [
    aws_iam_user.denys_platon.name,
    aws_iam_user.ivan_petrenko.name
  ]

  group = aws_iam_group.group2.name
}

# Для group1 створюємо тільки access keys (доступ через CLI).
# УВАГА: секретні ключі зберігаються в state-файлі Terraform.
resource "aws_iam_access_key" "engine" {
  user = aws_iam_user.engine.name
}

resource "aws_iam_access_key" "ci" {
  user = aws_iam_user.ci.name
}

# Політика для group1 — тільки ReadOnly доступ до всіх сервісів (через CLI)
resource "aws_iam_group_policy_attachment" "group1_readonly" {
  group      = aws_iam_group.group1.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# Політика для group2 — повний доступ (адміністратори)
resource "aws_iam_group_policy_attachment" "group2_admin" {
  group      = aws_iam_group.group2.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

############################
# ЕТАП 2 — РОЛІ В АКАУНТІ 000000000000
############################

# Trust policy для roleA — хто може assume-ити цю роль
data "aws_iam_policy_document" "roleA_assume" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRole",
    ]

    principals {
      type = "AWS"
      # Дозволяємо assume з усього root-принципала акаунта.
      # В реальних системах краще звужувати до конкретних ролей/користувачів.
      identifiers = ["arn:aws:iam::000000000000:root"]
    }
  }
}

# Політика для roleA — повний доступ до всіх сервісів, КРІМ IAM
data "aws_iam_policy_document" "roleA_policy" {
  # Allow на всі дії
  statement {
    effect = "Allow"

    actions   = ["*"]
    resources = ["*"]
  }

  # Явний Deny на IAM (deny має пріоритет над allow)
  statement {
    effect = "Deny"

    actions   = ["iam:*"]
    resources = ["*"]
  }
}

# Роль roleA
resource "aws_iam_role" "roleA" {
  name               = "roleA"
  assume_role_policy = data.aws_iam_policy_document.roleA_assume.json
}

# Inline policy для roleA
resource "aws_iam_role_policy" "roleA_inline" {
  name   = "roleA-policy"
  role   = aws_iam_role.roleA.id
  policy = data.aws_iam_policy_document.roleA_policy.json
}

#######################################################
# roleB — сервісна роль, яка може assume-ити roleC в акаунті 1111111111
#######################################################

# Trust policy для roleB — хто може assume-ити roleB
data "aws_iam_policy_document" "roleB_assume" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRole",
    ]

    principals {
      type = "AWS"
      # Знову ж таки — тут root акаунта, але можна звузити в реальному проєкті
      identifiers = ["arn:aws:iam::000000000000:root"]
    }
  }
}

# Політика для roleB — дозвіл робити sts:AssumeRole для roleC в іншому акаунті
data "aws_iam_policy_document" "roleB_policy" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRole",
    ]

    resources = [
      "arn:aws:iam::1111111111:role/roleC"
    ]
  }
}

# Роль roleB
resource "aws_iam_role" "roleB" {
  name               = "roleB"
  assume_role_policy = data.aws_iam_policy_document.roleB_assume.json
}

# Inline policy для roleB
resource "aws_iam_role_policy" "roleB_inline" {
  name   = "roleB-policy"
  role   = aws_iam_role.roleB.id
  policy = data.aws_iam_policy_document.roleB_policy.json
}
