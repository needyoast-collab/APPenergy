from rest_framework import serializers
from .models import Project, EstimateItem

class EstimateItemSerializer(serializers.ModelSerializer):
    class Meta:
        model = EstimateItem
        fields = '__all__'

class ProjectSerializer(serializers.ModelSerializer):
    # Встраиваем смету внутрь проекта
    # estimateitem_set — это стандартное имя, которое Django дает для связи
    estimate_items = EstimateItemSerializer(source='estimateitem_set', many=True, read_only=True)

    class Meta:
        model = Project
        # Добавляем новое поле 'estimate_items' в список полей
        fields = ['id', 'name', 'address', 'budget', 'start_date', 'estimate_items']
from rest_framework import serializers
from core.models import Project, EstimateItem  # <--- Проверь этот импорт

class EstimateItemSerializer(serializers.ModelSerializer):
    class Meta:
        model = EstimateItem
        fields = '__all__'

class ProjectSerializer(serializers.ModelSerializer):
    estimate_items = EstimateItemSerializer(many=True, read_only=True)
    
    class Meta:
        model = Project
        fields = ['id', 'name', 'address', 'budget', 'estimate_items']       