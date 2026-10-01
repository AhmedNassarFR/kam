import 'package:flutter_test/flutter_test.dart';
import 'package:kam/core/constants/app_enums.dart';
import 'package:kam/core/services/sms_transaction_parser.dart';

void main() {
  group('SmsTransactionParser Tests', () {
    test('Debit Card Purchase is parsed with title Purchased and rich details', () {
      const msg =
          'Your Debit Card **0359 had a Successful transaction of EGP 241.50 @KH GOMLA MARKETELHARAM S,your available bal.EGP18216.49 for lost/stolen card call 16607';

      final parsed = SmsTransactionParser.parse('CIB', msg);

      expect(parsed, isNotNull);
      expect(parsed!.amount, 241.50);
      expect(parsed.currency, 'EGP');
      expect(parsed.kind, TransactionKind.expense);
      expect(parsed.categoryType, SmsCategoryType.purchased);
      expect(parsed.displayTitle, 'Purchased');
      expect(parsed.cardOrAccount, 'Debit Card **0359');
      expect(parsed.merchant, 'KH GOMLA MARKETELHARAM S');
      expect(parsed.availableBalance, '18216.49 EGP');
      expect(parsed.detailedDescription, contains('KH GOMLA MARKETELHARAM S'));
      expect(parsed.detailedDescription, contains('Debit Card **0359'));
      expect(parsed.detailedDescription, contains('18216.49 EGP'));
      expect(parsed.detailedDescription, contains('CIB'));
    });

    test('IPN Transfer Received is parsed with title InstaPay Received', () {
      const msg =
          'IPN transfer received with amount of EGP 5000.00 on 8415 on 01/09 at 02:22 AM. Ref# fd34fb36. For more details call 16607.';

      final parsed = SmsTransactionParser.parse('InstaPay', msg);

      expect(parsed, isNotNull);
      expect(parsed!.amount, 5000.00);
      expect(parsed.currency, 'EGP');
      expect(parsed.kind, TransactionKind.income);
      expect(parsed.categoryType, SmsCategoryType.instaPayReceived);
      expect(parsed.displayTitle, 'InstaPay Received');
      expect(parsed.cardOrAccount, 'حساب 8415');
      expect(parsed.referenceNumber, 'Ref# fd34fb36');
      expect(parsed.detailedDescription, contains('حساب 8415'));
      expect(parsed.detailedDescription, contains('Ref# fd34fb36'));
      expect(parsed.detailedDescription, contains('InstaPay'));
    });

    test('IPN Transfer Sent is parsed with title InstaPay Sent', () {
      const msg =
          'IPN transfer sent with amount of EGP 131.00 from 8415 on 01/09 at 03:07 PM. Ref# ec66e5a6. For more details call 16607.';

      final parsed = SmsTransactionParser.parse('InstaPay', msg);

      expect(parsed, isNotNull);
      expect(parsed!.amount, 131.00);
      expect(parsed.currency, 'EGP');
      expect(parsed.kind, TransactionKind.expense);
      expect(parsed.categoryType, SmsCategoryType.instaPaySent);
      expect(parsed.displayTitle, 'InstaPay Sent');
      expect(parsed.cardOrAccount, 'حساب 8415');
      expect(parsed.referenceNumber, 'Ref# ec66e5a6');
      expect(parsed.detailedDescription, contains('حساب 8415'));
      expect(parsed.detailedDescription, contains('Ref# ec66e5a6'));
      expect(parsed.detailedDescription, contains('InstaPay'));
    });

    test('Banque Misr 19623 Instant Transfer Sent is parsed as InstaPay Sent', () {
      const msg =
          'تم تنفيذ تحويل لحظي من حسابكم رقم 0130 بمبلغ 100.00 جم إلى AHMED H** A M**** رقم مرجعي 712114659735 يوم 09-30 الساعة 18:49 للمزيد اتصل بـ 19623';

      final parsed = SmsTransactionParser.parse('19623', msg);

      expect(parsed, isNotNull);
      expect(parsed!.amount, 100.00);
      expect(parsed.currency, 'EGP');
      expect(parsed.kind, TransactionKind.expense);
      expect(parsed.categoryType, SmsCategoryType.instaPaySent);
      expect(parsed.displayTitle, 'InstaPay Sent');
      expect(parsed.cardOrAccount, 'حساب 0130');
      expect(parsed.merchant, 'AHMED H** A M****');
      expect(parsed.referenceNumber, 'Ref# 712114659735');
    });

    test('Banque Misr 19623 Instant Transfer Received is parsed as InstaPay Received', () {
      const msg =
          'تم إضافة تحويل لحظي لحسابكم رقم 0130 بمبلغ 100.00 جم من AHMED HAZEM AHMED MAHMOUD رقم مرجعي 388140837522 يوم 09-30 الساعة 18:47 للمزيد اتصل بـ 19623';

      final parsed = SmsTransactionParser.parse('19623', msg);

      expect(parsed, isNotNull);
      expect(parsed!.amount, 100.00);
      expect(parsed.currency, 'EGP');
      expect(parsed.kind, TransactionKind.income);
      expect(parsed.categoryType, SmsCategoryType.instaPayReceived);
      expect(parsed.displayTitle, 'InstaPay Received');
      expect(parsed.cardOrAccount, 'حساب 0130');
      expect(parsed.merchant, 'AHMED HAZEM AHMED MAHMOUD');
      expect(parsed.referenceNumber, 'Ref# 388140837522');
    });

    test('Debit Card ATM deduction with Arabic numbers and attached text is parsed as Purchased', () {
      const msg =
          'تم خصم 3200 EGP من بطاقة الخصم المباشر رقم1405 عندNBE ATM374                يوم30/09/26 الساعة18:16 المتاح27726.01EGP  للمزيد اتصل ب ١٩٦٢٣';

      final parsed = SmsTransactionParser.parse('19623', msg);

      expect(parsed, isNotNull);
      expect(parsed!.amount, 3200.00);
      expect(parsed.currency, 'EGP');
      expect(parsed.kind, TransactionKind.expense);
      expect(parsed.categoryType, SmsCategoryType.purchased);
      expect(parsed.displayTitle, 'Purchased');
      expect(parsed.cardOrAccount, 'بطاقة الخصم المباشر رقم1405');
      expect(parsed.merchant, 'NBE ATM374');
      expect(parsed.availableBalance, '27726.01 EGP');
    });

    test('InstaPay Push Notification Received is parsed accurately', () {
      const notif = 'You have received  10.00 EGP from heba.abdo80@instapay';

      final parsed = SmsTransactionParser.parse('InstaPay', notif);

      expect(parsed, isNotNull);
      expect(parsed!.amount, 10.00);
      expect(parsed.currency, 'EGP');
      expect(parsed.kind, TransactionKind.income);
      expect(parsed.categoryType, SmsCategoryType.instaPayReceived);
      expect(parsed.displayTitle, 'InstaPay Received');
      expect(parsed.merchant, 'heba.abdo80@instapay');
    });

    test('InstaPay Arabic Notification استلام نقود is parsed as InstaPay Received', () {
      const notif = 'استلام نقود: تم استلام 150.00 جم من heba.abdo80@instapay';

      final parsed = SmsTransactionParser.parse('InstaPay', notif);

      expect(parsed, isNotNull);
      expect(parsed!.amount, 150.00);
      expect(parsed.currency, 'EGP');
      expect(parsed.kind, TransactionKind.income);
      expect(parsed.categoryType, SmsCategoryType.instaPayReceived);
      expect(parsed.displayTitle, 'InstaPay Received');
      expect(parsed.merchant, 'heba.abdo80@instapay');
    });

    test('InstaPay Arabic Notification إرسال نقود is parsed as InstaPay Sent', () {
      const notif = 'إرسال نقود: تم إرسال 200.00 جم إلى mohamed@instapay';

      final parsed = SmsTransactionParser.parse('InstaPay', notif);

      expect(parsed, isNotNull);
      expect(parsed!.amount, 200.00);
      expect(parsed.currency, 'EGP');
      expect(parsed.kind, TransactionKind.expense);
      expect(parsed.categoryType, SmsCategoryType.instaPaySent);
      expect(parsed.displayTitle, 'InstaPay Sent');
      expect(parsed.merchant, 'mohamed@instapay');
    });

    test('ATM cash withdrawal in Arabic is categorized as Purchased', () {
      const msg = 'تم سحب نقدي بمبلغ 1500 جم من ماكينة BM ATM 123';

      final parsed = SmsTransactionParser.parse('BanqueMisr', msg);

      expect(parsed, isNotNull);
      expect(parsed!.amount, 1500.00);
      expect(parsed.currency, 'EGP');
      expect(parsed.kind, TransactionKind.expense);
      expect(parsed.categoryType, SmsCategoryType.purchased);
      expect(parsed.displayTitle, 'Purchased');
      expect(parsed.merchant, contains('BM ATM 123'));
    });
  });
}
