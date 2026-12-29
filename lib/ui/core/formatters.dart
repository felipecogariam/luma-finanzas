import 'package:intl/intl.dart';
import 'package:luma_finanzas/domain/models/finance_models.dart';

class FinanceFormatters {
  static String formatFromCop(
    double amountCop,
    CurrencyCode displayCurrency, {
    bool hideAmounts = false,
    bool showSign = false,
    bool compact = false,
  }) {
    if (hideAmounts) {
      return '${displayCurrency.symbol} ••••••';
    }
    final converted = CurrencyCode.cop.convertTo(amountCop, displayCurrency);
    return formatAmount(
      converted,
      displayCurrency,
      showSign: showSign,
      compact: compact,
    );
  }

  static String formatAmount(
    double amount,
    CurrencyCode currency, {
    bool hideAmounts = false,
    bool showSign = false,
    bool compact = false,
  }) {
    if (hideAmounts) {
      return '${currency.symbol} ••••••';
    }
    final isNegative = amount < 0;
    final absVal = amount.abs();
    final sign = isNegative
        ? '-'
        : (showSign && absVal > 0 ? '+' : '');

    if (compact && absVal >= 1000000) {
      final millions = absVal / 1000000;
      return '$sign${currency.symbol}${millions.toStringAsFixed(millions >= 10 ? 1 : 2)}M';
    }
    if (compact && absVal >= 10000) {
      final thousands = absVal / 1000;
      return '$sign${currency.symbol}${thousands.toStringAsFixed(0)}k';
    }

    final formatter = NumberFormat.currency(
      locale: currency == CurrencyCode.cop ? 'es_CO' : 'en_US',
      symbol: '',
      decimalDigits: currency.decimals,
    );
    final formatted = formatter.format(absVal).trim();
    return '$sign${currency.symbol}$formatted';
  }

  static String formatShortDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Hoy';
    if (diff == 1) return 'Ayer';
    if (diff == -1) return 'Mañana';
    const months = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  static String formatDayHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Hoy';
    if (diff == 1) return 'Ayer';
    const weekdays = [
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado',
      'Domingo',
    ];
    const months = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String formatMonthYear(DateTime date) {
    const months = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  static String formatShortMonth(int month) {
    const months = [
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic',
    ];
    return months[(month - 1).clamp(0, 11)];
  }
}
