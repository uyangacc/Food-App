import re

from django.core.exceptions import ValidationError


class LetterAndDigitPasswordValidator:
    def validate(self, password, user=None):
        if not re.search(r"[A-Za-zА-Яа-яЁёӨөҮү]", password):
            raise ValidationError(
                "Нууц үг дор хаяж нэг үсэг агуулна.",
                code="password_no_letter",
            )
        if not re.search(r"[0-9]", password):
            raise ValidationError(
                "Нууц үг дор хаяж нэг тоо агуулна.",
                code="password_no_digit",
            )

    def get_help_text(self):
        return "Нууц үг дор хаяж нэг үсэг, нэг тоо агуулна."
