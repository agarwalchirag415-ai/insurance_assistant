import 'package:intl/intl.dart';

enum ReminderTone { friendly, professional, urgent }

enum ReminderLanguage { english, hindi, hinglish }

extension ReminderLanguageX on ReminderLanguage {
  String get label {
    switch (this) {
      case ReminderLanguage.english:
        return 'English';
      case ReminderLanguage.hindi:
        return 'Hindi';
      case ReminderLanguage.hinglish:
        return 'Hinglish';
    }
  }
}

class ReminderInput {
  final String clientName;
  final String policyName;
  final DateTime renewalDate;
  final double? premiumAmount;
  final ReminderTone tone;
  final ReminderLanguage language;

  const ReminderInput({
    required this.clientName,
    required this.policyName,
    required this.renewalDate,
    this.premiumAmount,
    this.tone = ReminderTone.professional,
    this.language = ReminderLanguage.english,
  });
}

class GenerateReminderMessage {
  String call(ReminderInput input) {
    final dateFmt = DateFormat('dd MMM yyyy');
    final renewal = dateFmt.format(input.renewalDate);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(input.renewalDate.year, input.renewalDate.month,
        input.renewalDate.day);
    final days = dueDay.difference(today).inDays;
    final amount = input.premiumAmount != null
        ? '₹${input.premiumAmount!.toStringAsFixed(0)}'
        : null;

    switch (input.language) {
      case ReminderLanguage.english:
        return _english(input, renewal, days, amount);
      case ReminderLanguage.hindi:
        return _hindi(input, renewal, days, amount);
      case ReminderLanguage.hinglish:
        return _hinglish(input, renewal, days, amount);
    }
  }

  String _english(
      ReminderInput i, String renewal, int days, String? amount) {
    final timeline = days < 0
        ? 'was due on $renewal (${days.abs()} day(s) ago)'
        : days == 0
            ? 'is due today, $renewal'
            : 'is due on $renewal (in $days day(s))';
    final amt = amount != null ? ' of $amount' : '';
    switch (i.tone) {
      case ReminderTone.professional:
        return 'Dear ${i.clientName},\n\n'
            'This is a friendly reminder that your ${i.policyName} policy '
            'premium$amt $timeline. To avoid any lapse in coverage, kindly '
            'complete the renewal at your earliest convenience.\n\n'
            'Please feel free to reach out if you have any questions or need '
            'assistance with the payment.\n\n'
            'Best regards,\nYour Insurance Advisor';
      case ReminderTone.friendly:
        final amtF = amount != null ? ' ($amount)' : '';
        return 'Hi ${i.clientName}! 👋\n\n'
            'Just a quick heads-up — your ${i.policyName} renewal$amtF $timeline. '
            'Want me to help you wrap it up today?\n\n'
            'Let me know if you have any questions!\n\nThanks,\nYour Insurance Advisor';
      case ReminderTone.urgent:
        return 'Dear ${i.clientName},\n\n'
            'IMPORTANT: Your ${i.policyName} policy premium$amt $timeline. '
            'A lapse will result in loss of coverage and may affect future '
            'renewal terms.\n\n'
            'Please act today to ensure your protection continues uninterrupted.\n\n'
            'Regards,\nYour Insurance Advisor';
    }
  }

  String _hindi(ReminderInput i, String renewal, int days, String? amount) {
    final timeline = days < 0
        ? '$renewal ko due tha (${days.abs()} din pehle)'.replaceAll(
            'pehle',
            'पहले',
          )
        : days == 0
            ? 'aaj $renewal ko due hai'
            : '$renewal ko due hai ($days din mein)';
    final amt = amount != null ? ' ka $amount' : '';
    switch (i.tone) {
      case ReminderTone.professional:
        return 'प्रिय ${i.clientName},\n\n'
            'यह आपको याद दिलाने के लिए है कि आपकी ${i.policyName} पॉलिसी का प्रीमियम$amt '
            '${days < 0 ? '$renewal को due था (${days.abs()} दिन पहले)' : days == 0 ? 'आज $renewal को due है' : '$renewal को due है ($days दिन में)'}। '
            'कवरेज में किसी भी रुकावट से बचने के लिए, कृपया जल्द से जल्द रिन्यूअल पूरा करें।\n\n'
            'किसी भी प्रश्न के लिए मुझसे संपर्क करें।\n\n'
            'सादर,\nआपका इंश्योरेंस सलाहकार';
      case ReminderTone.friendly:
        return 'नमस्ते ${i.clientName} जी! 🙏\n\n'
            'आपकी ${i.policyName} पॉलिसी का रिन्यूअल$amt $timeline। '
            'क्या मैं आज ही आपकी मदद करूँ?\n\n'
            'धन्यवाद,\nआपका इंश्योरेंस सलाहकार';
      case ReminderTone.urgent:
        return 'प्रिय ${i.clientName},\n\n'
            'महत्वपूर्ण: आपकी ${i.policyName} पॉलिसी का प्रीमियम$amt $timeline। '
            'पॉलिसी lapse होने पर कवरेज समाप्त हो जाएगी।\n\n'
            'कृपया आज ही भुगतान करें।\n\n'
            'सादर,\nआपका इंश्योरेंस सलाहकार';
    }
  }

  String _hinglish(
      ReminderInput i, String renewal, int days, String? amount) {
    final timeline = days < 0
        ? '$renewal ko due tha (${days.abs()} din pehle)'
        : days == 0
            ? 'aaj $renewal ko due hai'
            : '$renewal ko due hai ($days din mein)';
    final amt = amount != null ? ' ka $amount' : '';
    switch (i.tone) {
      case ReminderTone.professional:
        return 'Dear ${i.clientName},\n\n'
            'Aapki ${i.policyName} policy ka premium$amt $timeline. '
            'Coverage continue rakhne ke liye, kripya jaldi se renewal complete karein.\n\n'
            'Koi bhi sawaal ho toh batayein.\n\n'
            'Regards,\nAapka Insurance Advisor';
      case ReminderTone.friendly:
        return 'Hi ${i.clientName}! 👋\n\n'
            'Bas yaad dilana tha — aapki ${i.policyName} renewal$amt $timeline. '
            'Aaj hi sort kar dein?\n\n'
            'Thanks,\nAapka Insurance Advisor';
      case ReminderTone.urgent:
        return 'Dear ${i.clientName},\n\n'
            'IMPORTANT: Aapki ${i.policyName} policy ka premium$amt $timeline. '
            'Lapse hua toh coverage chali jayegi.\n\n'
            'Please aaj hi action lein.\n\n'
            'Regards,\nAapka Insurance Advisor';
    }
  }
}
