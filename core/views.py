import os
from django.conf import settings
from django.http import HttpResponse
from rest_framework import viewsets
from .models import Project, EstimateItem
from .serializers import ProjectSerializer, EstimateItemSerializer

# --- БИБЛИОТЕКИ ДЛЯ PDF ---
from reportlab.pdfgen import canvas
from reportlab.lib.pagesizes import A4
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont

# --- БИБЛИОТЕКИ ДЛЯ XLS ---
import openpyxl # <-- Для экселя
from openpyxl.styles import Font, Alignment, Border, Side # <-- Для красоты

# --- API (Официанты для React) ---

class ProjectViewSet(viewsets.ModelViewSet):
    queryset = Project.objects.all()
    serializer_class = ProjectSerializer

class EstimateItemViewSet(viewsets.ModelViewSet):
    queryset = EstimateItem.objects.all()
    serializer_class = EstimateItemSerializer

# --- PDF ГЕНЕРАТОР ---

def project_pdf(request, pk):
    # 1. Получаем проект
    try:
        project = Project.objects.get(pk=pk)
    except Project.DoesNotExist:
        return HttpResponse("Project not found", status=404)

    # 2. Настраиваем ответ
    response = HttpResponse(content_type='application/pdf')
    # Имя файла транслитом или цифрами, чтобы не было проблем с кодировкой в браузере
    filename = f"Project-{pk}.pdf"
    response['Content-Disposition'] = f'attachment; filename="{filename}"'

    # 3. Создаем PDF
    p = canvas.Canvas(response, pagesize=A4)
    width, height = A4

    # --- ШРИФТЫ ---
    # Пытаемся найти шрифт Roboto в папке core
    font_path = os.path.join(settings.BASE_DIR, 'core', 'Roboto-Regular.ttf')
    
    # Если шрифт есть — используем его (для русского языка)
    # Если нет — используем стандартный Helvetica (русский не покажет)
    try:
        pdfmetrics.registerFont(TTFont('RusFont', font_path))
        font_name = 'RusFont'
    except:
        font_name = 'Helvetica'

    # --- ЗАГОЛОВОК ---
    p.setFont(font_name, 24)
    p.drawString(50, height - 50, f"Смета: {project.name}")

    p.setFont(font_name, 12)
    p.drawString(50, height - 80, f"Адрес: {project.address}")
    p.drawString(50, height - 100, f"Дата начала: {str(project.start_date)}")

    # --- ТАБЛИЦА ---
    y = height - 150
    
    # Шапка
    p.setFont(font_name, 10)
    p.drawString(50, y, "НАИМЕНОВАНИЕ")
    p.drawString(300, y, "КОЛ-ВО")
    p.drawString(380, y, "ЦЕНА")
    p.drawString(480, y, "СУММА")
    
    p.line(50, y-5, 550, y-5)
    y -= 25

    total_sum = 0

    # Перебираем работы
    for item in project.estimateitem_set.all():
        # Если страница кончилась — добавляем новую
        if y < 50:
            p.showPage()
            y = height - 50
            p.setFont(font_name, 10)

        item_total = item.quantity * item.price
        total_sum += item_total
        
        # Рисуем строку
        # Отрезаем имя, если слишком длинное
        short_name = str(item.name)[:40] 
        p.drawString(50, y, short_name)
        
        p.drawString(300, y, f"{float(item.quantity)} {item.unit}")
        p.drawString(380, y, f"{float(item.price):,.2f}")
        p.drawString(480, y, f"{item_total:,.2f}")
        
        y -= 20

    # --- ИТОГО ---
    p.line(50, y+10, 550, y+10)
    y -= 10
    
    p.setFont(font_name, 14)
    p.drawString(350, y-20, "ИТОГО:")
    p.drawString(480, y-20, f"{total_sum:,.2f} ₽")

    p.showPage()
    p.save()
    return response
# --- EXCEL ГЕНЕРАТОР ---

def project_excel(request, pk):
    try:
        project = Project.objects.get(pk=pk)
    except Project.DoesNotExist:
        return HttpResponse("Project not found", status=404)

    # 1. Создаем книгу и лист
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = "Смета"

    # 2. Настраиваем стили
    bold_font = Font(bold=True)
    center_align = Alignment(horizontal='center')
    border_style = Border(
        left=Side(style='thin'), 
        right=Side(style='thin'), 
        top=Side(style='thin'), 
        bottom=Side(style='thin')
    )

    # 3. Заголовок
    ws['A1'] = f"Смета: {project.name}"
    ws['A1'].font = Font(size=14, bold=True)
    
    ws['A2'] = f"Адрес: {project.address}"
    ws['A3'] = f"Дата: {project.start_date}"

    # 4. Шапка таблицы (строка 5)
    headers = ["Тип", "Наименование", "Кол-во", "Ед.", "Цена", "Сумма"]
    for col_num, header in enumerate(headers, 1):
        cell = ws.cell(row=5, column=col_num, value=header)
        cell.font = bold_font
        cell.alignment = center_align
        cell.border = border_style

    # Настройка ширины колонок
    ws.column_dimensions['A'].width = 10
    ws.column_dimensions['B'].width = 40
    ws.column_dimensions['C'].width = 10
    ws.column_dimensions['E'].width = 15
    ws.column_dimensions['F'].width = 15

    # 5. Заполняем данными
    row_num = 6
    total_sum = 0

    for item in project.estimateitem_set.all():
        # Тип (Работа/Материал)
        type_icon = "🧱" if item.item_type == 'material' else "🔨"
        
        ws.cell(row=row_num, column=1, value=type_icon).alignment = center_align
        ws.cell(row=row_num, column=2, value=item.name)
        ws.cell(row=row_num, column=3, value=item.quantity).alignment = center_align
        ws.cell(row=row_num, column=4, value=item.unit).alignment = center_align
        ws.cell(row=row_num, column=5, value=item.price)
        
        # Формула суммы (или просто число)
        total = item.quantity * item.price
        ws.cell(row=row_num, column=6, value=total)
        
        # Красим границы
        for col in range(1, 7):
            ws.cell(row=row_num, column=col).border = border_style
            
        total_sum += total
        row_num += 1

    # 6. Итого
    ws.cell(row=row_num, column=5, value="ИТОГО:").font = bold_font
    ws.cell(row=row_num, column=6, value=total_sum).font = bold_font

    # 7. Отдаем файл
    response = HttpResponse(content_type='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')
    filename = f"Project-{pk}.xlsx"
    response['Content-Disposition'] = f'attachment; filename="{filename}"'
    
    wb.save(response)
    return response
from rest_framework import viewsets
from core.models import Project, EstimateItem
from core.serializers import ProjectSerializer, EstimateItemSerializer

class ProjectViewSet(viewsets.ModelViewSet):
    queryset = Project.objects.all()
    serializer_class = ProjectSerializer

# --- ДОБАВЛЯЕМ ВОТ ЭТОТ КЛАСС ---
class EstimateItemViewSet(viewsets.ModelViewSet):
    queryset = EstimateItem.objects.all()
    serializer_class = EstimateItemSerializer