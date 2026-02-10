from django.contrib import admin
from .models import Project, EstimateItem

# 1. Создаем "Встроенную таблицу" для сметы (TabularInline)
class EstimateItemInline(admin.TabularInline):
    model = EstimateItem
    extra = 1 # Сколько пустых строк показывать внизу (для быстрой добавки)

# 2. Настраиваем Проект
@admin.register(Project)
class ProjectAdmin(admin.ModelAdmin):
    list_display = ('name', 'address', 'budget', 'start_date')
    search_fields = ('name',)
    # ВСТАВЛЯЕМ СМЕТУ ВНУТРЬ ПРОЕКТА
    inlines = [EstimateItemInline]

# 3. Оставляем отдельный доступ к позициям (если нужно)
@admin.register(EstimateItem)
class EstimateItemAdmin(admin.ModelAdmin):
    list_display = ('project', 'name', 'quantity', 'price', 'total_cost_display')
    list_filter = ('project',)

    def total_cost_display(self, obj):
        return obj.total_cost()
    total_cost_display.short_description = "Итоговая сумма"