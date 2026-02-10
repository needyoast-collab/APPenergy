from django.db import models

# 1. Модель ПРОЕКТА (Стройка)
class Project(models.Model):
    name = models.CharField(max_length=200, verbose_name="Название объекта")
    address = models.CharField(max_length=300, verbose_name="Адрес", blank=True)
    budget = models.DecimalField(max_digits=12, decimal_places=2, default=0, verbose_name="Бюджет")
    start_date = models.DateField(verbose_name="Дата начала", null=True, blank=True)
    
    class Meta:
        verbose_name = "Проект"
        verbose_name_plural = "Проекты"

    def __str__(self):
        return self.name

# 2. Модель ПОЗИЦИИ В СМЕТЕ (Работа или Материал)
class EstimateItem(models.Model):
    # Варианты выбора
    TYPES = (
        ('work', 'Работа'),
        ('material', 'Материал'),
    )

    project = models.ForeignKey(Project, on_delete=models.CASCADE, verbose_name="Проект")
    name = models.CharField(max_length=200, verbose_name="Название")
    
    # <-- НОВОЕ ПОЛЕ
    item_type = models.CharField(max_length=20, choices=TYPES, default='work', verbose_name="Тип")
    
    unit = models.CharField(max_length=20, verbose_name="Ед. изм.", default="шт")
    quantity = models.DecimalField(max_digits=10, decimal_places=2, verbose_name="Количество")
    price = models.DecimalField(max_digits=10, decimal_places=2, verbose_name="Цена за ед.")
    
    def __str__(self):
        return self.name