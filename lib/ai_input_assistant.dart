// أضف هذا الملف في نفس مجلد DataPage: ai_input_assistant.dart
import 'dart:async';
import 'package:flutter/material.dart';

class AIInputAssistant {
  Timer? _debounceTimer;
  
  // تحليل النص وتقديم اقتراحات ذكية
  Map<String, dynamic> analyzeText(String text, String fieldName) {
    Map<String, dynamic> result = <String, dynamic>{
      'suggestions': <String>[],
      'corrections': <String>[],
      'warnings': <String>[],
      'autoFill': <String, dynamic>{},
      'predictions': <String>[],
    };

    if (text.isEmpty) return result;

    switch (fieldName) {
      case 'الاسم الرباعي':
        return _analyzeName(text);
      case 'الدولة & المحافظة':
        return _analyzeLocation(text);
      case 'الدور في الفريق':
        return _analyzeRole(text);
      case 'الرقم المميز (ID)':
        return _analyzeID(text);
      case 'الباركود':
        return _analyzeBarcode(text);
      default:
        return result;
    }
  }

  Map<String, dynamic> _analyzeName(String text) {
    Map<String, dynamic> result = <String, dynamic>{
      'suggestions': <String>[],
      'corrections': <String>[],
      'warnings': <String>[],
      'autoFill': <String, dynamic>{},
      'predictions': <String>[],
    };

    // تنظيف النص من المسافات الزائدة
    String cleanedText = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleanedText != text) {
      (result['corrections'] as List<String>).add('تم إزالة المسافات الزائدة');
      (result['autoFill'] as Map<String, dynamic>)['cleaned'] = cleanedText;
    }

    // التحقق من عدد الكلمات
    List<String> words = cleanedText.split(' ');
    if (words.length < 2) {
      (result['warnings'] as List<String>).add('الاسم قصير جداً، يفضل أن يكون رباعي');
    } else if (words.length > 6) {
      (result['warnings'] as List<String>).add('الاسم طويل جداً، تحقق من المسافات الزائدة');
    }

    // التحقق من وجود أرقام في الاسم
    if (RegExp(r'\d').hasMatch(text)) {
      (result['corrections'] as List<String>).add('يحتوي الاسم على أرقام');
      String withoutNumbers = text.replaceAll(RegExp(r'\d'), '');
      (result['autoFill'] as Map<String, dynamic>)['noNumbers'] = withoutNumbers;
    }

    // تحويل إلى حالة عنوانية
    String titleCase = _toTitleCase(cleanedText);
    if (titleCase != cleanedText) {
      (result['suggestions'] as List<String>).add('تنسيق مقترح: $titleCase');
      (result['autoFill'] as Map<String, dynamic>)['titleCase'] = titleCase;
    }

    // كشف الجنس من الاسم
    String? detectedGender = _detectGenderFromName(cleanedText);
    if (detectedGender != null) {
      (result['suggestions'] as List<String>).add('الجنس المقترح: $detectedGender');
      (result['autoFill'] as Map<String, dynamic>)['gender'] = detectedGender;
    }

    return result;
  }

  Map<String, dynamic> _analyzeLocation(String text) {
    Map<String, dynamic> result = <String, dynamic>{
      'suggestions': <String>[],
      'corrections': <String>[],
      'warnings': <String>[],
      'autoFill': <String, dynamic>{},
      'predictions': <String>[],
    };

    String cleanedText = text.trim();
    
    // قائمة الدول العربية
    List<String> arabCountries = [
      'اليمن', 'السعودية', 'الإمارات', 'قطر', 'عمان', 'الكويت',
      'البحرين', 'الأردن', 'مصر', 'العراق', 'سوريا', 'لبنان'
    ];

    // قائمة المدن اليمنية
    List<String> yemenCities = [
      'صنعاء', 'عدن', 'تعز', 'الحديدة', 'حضرموت', 'المكلا',
      'إب', 'ذمار', 'البيضاء', 'عمران', 'لحج', 'شبوة'
    ];

    // البحث عن الدولة
    String? detectedCountry;
    for (String country in arabCountries) {
      if (cleanedText.contains(country)) {
        detectedCountry = country;
        break;
      }
    }

    // البحث عن المدينة
    String? detectedCity;
    for (String city in yemenCities) {
      if (cleanedText.contains(city)) {
        detectedCity = city;
        break;
      }
    }

    // اقتراح تنسيق
    if (detectedCountry != null && detectedCity != null) {
      String formatted = '$detectedCountry - $detectedCity';
      if (formatted != cleanedText) {
        (result['suggestions'] as List<String>).add('تنسيق مقترح: $formatted');
        (result['autoFill'] as Map<String, dynamic>)['formatted'] = formatted;
      }
    } else if (detectedCountry != null && detectedCity == null) {
      (result['warnings'] as List<String>).add('لم يتم تحديد المدينة');
      (result['suggestions'] as List<String>).add('أضف المدينة بعد الدولة');
    } else if (detectedCountry == null && cleanedText.isNotEmpty) {
      (result['warnings'] as List<String>).add('لم يتم تحديد الدولة');
      (result['suggestions'] as List<String>).add('حدد الدولة أولاً (مثال: اليمن)');
    }

    return result;
  }

  Map<String, dynamic> _analyzeRole(String text) {
    Map<String, dynamic> result = <String, dynamic>{
      'suggestions': <String>[],
      'corrections': <String>[],
      'warnings': <String>[],
      'autoFill': <String, dynamic>{},
      'predictions': <String>[],
    };

    String cleanedText = text.trim();
    
    // قائمة الأدوار الشائعة
    List<String> commonRoles = [
      'مطور ويب', 'مطور تطبيقات', 'مصمم جرافيك', 'مدير مشروع',
      'محلل بيانات', 'كاتب محتوى', 'مسوق إلكتروني', 'مدير مبيعات',
      'مهندس برمجيات', 'مدير تقني', 'منسق فريق', 'مراجع جودة'
    ];

    // اقتراح أدوار مشابهة
    if (cleanedText.isNotEmpty) {
      List<String> similarRoles = commonRoles.where((role) {
        return role.toLowerCase().contains(cleanedText.toLowerCase()) ||
               cleanedText.toLowerCase().contains(role.toLowerCase());
      }).toList();

      if (similarRoles.isNotEmpty) {
        result['predictions'] = similarRoles.take(3).toList();
      }
    }

    // تحذير إذا كان النص قصيراً
    if (cleanedText.length < 3 && cleanedText.isNotEmpty) {
      (result['warnings'] as List<String>).add('الدور قصير جداً، كن أكثر وصفاً');
    }

    return result;
  }

  Map<String, dynamic> _analyzeID(String text) {
    Map<String, dynamic> result = <String, dynamic>{
      'suggestions': <String>[],
      'corrections': <String>[],
      'warnings': <String>[],
      'autoFill': <String, dynamic>{},
      'predictions': <String>[],
    };

    String cleanedText = text.trim();
    
    // التحقق من التنسيق
    if (cleanedText.isNotEmpty) {
      // تحقق إذا كان يحتوي على رموز غير مسموحة
      if (RegExp(r'[!@#$%^&*()+=<>?/\\|]').hasMatch(cleanedText)) {
        (result['warnings'] as List<String>).add('يحتوي على رموز غير مسموحة');
        String cleaned = cleanedText.replaceAll(RegExp(r'[!@#$%^&*()+=<>?/\\|]'), '');
        (result['autoFill'] as Map<String, dynamic>)['cleaned'] = cleaned;
      }

      // تحقق من الطول
      if (cleanedText.length < 4) {
        (result['warnings'] as List<String>).add('الرقم قصير جداً، يفضل 8 أرقام على الأقل');
      }

      // اقتراح تنسيق إذا كان رقم طويل
      if (cleanedText.length > 8 && !cleanedText.contains('-')) {
        String formatted = _formatID(cleanedText);
        (result['suggestions'] as List<String>).add('تنسيق مقترح: $formatted');
        (result['autoFill'] as Map<String, dynamic>)['formatted'] = formatted;
      }
    }

    return result;
  }

  Map<String, dynamic> _analyzeBarcode(String text) {
    Map<String, dynamic> result = <String, dynamic>{
      'suggestions': <String>[],
      'corrections': <String>[],
      'warnings': <String>[],
      'autoFill': <String, dynamic>{},
      'predictions': <String>[],
    };

    String cleanedText = text.trim();
    
    // إذا كان فارغاً، اقتراح إنشاء باركود
    if (cleanedText.isEmpty) {
      (result['suggestions'] as List<String>).add('انقر على زر "توليد" لإنشاء باركود تلقائياً');
    } else {
      // تحقق من صحة الباركود (أرقام وحروف فقط)
      if (!RegExp(r'^[A-Za-z0-9\-]+$').hasMatch(cleanedText)) {
        (result['warnings'] as List<String>).add('يحتوي على رموز غير مسموحة في الباركود');
      }
      
      // اقتراح إضافة بادئة إذا لم تكن موجودة
      if (!cleanedText.startsWith('OUT-') && cleanedText.length > 5) {
        String withPrefix = 'OUT-$cleanedText';
        (result['suggestions'] as List<String>).add('باركود منظم: $withPrefix');
        (result['autoFill'] as Map<String, dynamic>)['withPrefix'] = withPrefix;
      }
    }

    return result;
  }

  String _toTitleCase(String text) {
    if (text.isEmpty) return '';
    
    List<String> words = text.split(' ');
    List<String> titleWords = [];
    
    for (String word in words) {
      if (word.isNotEmpty) {
        String firstChar = word[0];
        String rest = word.substring(1);
        
        // فقط إذا كان حرف عربي
        if (_isArabicChar(firstChar)) {
          titleWords.add(firstChar + rest.toLowerCase());
        } else {
          titleWords.add(word);
        }
      }
    }
    
    return titleWords.join(' ');
  }

  String? _detectGenderFromName(String name) {
    List<String> maleNames = [
      'محمد', 'أحمد', 'علي', 'حسن', 'حسين', 'خالد', 'سعيد',
      'محمود', 'ياسر', 'وليد', 'جمال', 'رامي', 'عمر', 'مازن'
    ];
    
    List<String> femaleNames = [
      'فاطمة', 'عائشة', 'مريم', 'سارة', 'نور', 'هدى', 'لمى',
      'آلاء', 'إيمان', 'جميلة', 'سلمى', 'رشا', 'لينا', 'هناء'
    ];
    
    String lowerName = name.toLowerCase();
    
    for (String name in maleNames) {
      if (lowerName.contains(name.toLowerCase())) {
        return 'ذكر';
      }
    }
    
    for (String name in femaleNames) {
      if (lowerName.contains(name.toLowerCase())) {
        return 'أنثى';
      }
    }
    
    return null;
  }

  String _formatID(String id) {
    if (id.length <= 8) return id;
    
    // تنسيق: XXXX-XXXX-XXXX
    List<String> parts = [];
    for (int i = 0; i < id.length; i += 4) {
      int end = i + 4;
      if (end > id.length) end = id.length;
      parts.add(id.substring(i, end));
    }
    
    return parts.join('-');
  }

  bool _isArabicChar(String char) {
    if (char.isEmpty) return false;
    int code = char.codeUnitAt(0);
    return (code >= 0x0600 && code <= 0x06FF);
  }

  void analyzeWithDebounce(
    String text, 
    String fieldName, 
    Function(Map<String, dynamic>) callback,
  ) {
    if (_debounceTimer != null) {
      _debounceTimer!.cancel();
    }
    
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      Map<String, dynamic> result = analyzeText(text, fieldName);
      callback(result);
    });
  }

  void dispose() {
    _debounceTimer?.cancel();
  }
}