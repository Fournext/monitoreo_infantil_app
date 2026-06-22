import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Colores principales
  static const Color primary = Color(0xFF2563EB); // Azul moderno y confiable
  static const Color secondary = Color(0xFF38BDF8); // Celeste para acentos y estados secundarios
  
  // Colores de estado y severidad
  static const Color success = Color(0xFF22C55E); // Verde para niño en área
  static const Color warning = Color(0xFFF97316); // Naranja para advertencias menores
  static const Color danger = Color(0xFFEF4444); // Rojo para alertas (fuera de área)
  
  // Colores de fondo y superficies
  static const Color background = Color(0xFFF8FAFC); // Fondo claro y limpio
  static const Color surface = Color(0xFFFFFFFF); // Superficie de tarjetas y contenedores
  static const Color border = Color(0xFFE2E8F0); // Color de borde suave
  
  // Colores de texto
  static const Color textPrimary = Color(0xFF0F172A); // Texto principal (casi negro)
  static const Color textSecondary = Color(0xFF64748B); // Texto secundario (gris azulado)
  static const Color textLight = Color(0xFF94A3B8); // Texto deshabilitado o de menor importancia

  // Extras
  static const Color cardShadow = Color(0x080F172A); // Sombra sutil para tarjetas
}
