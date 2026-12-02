from rest_framework import serializers
from .models import Recipe

class RecipeSerializer(serializers.ModelSerializer):
    category_name = serializers.CharField(
        source="category.name", read_only=True, allow_null=True
    )
    difficulty_name = serializers.CharField(
        source="difficulty.name", read_only=True, allow_null=True
    )

    class Meta:
        model = Recipe
        fields = '__all__'