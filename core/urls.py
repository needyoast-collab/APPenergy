from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import ProjectViewSet, EstimateItemViewSet, project_pdf, project_excel 

router = DefaultRouter()
router.register(r'projects', ProjectViewSet)
router.register(r'estimates', EstimateItemViewSet)

urlpatterns = [
    path('', include(router.urls)),
    path('projects/<int:pk>/pdf/', project_pdf, name='project_pdf'),
    path('projects/<int:pk>/excel/', project_excel, name='project_excel'),
]