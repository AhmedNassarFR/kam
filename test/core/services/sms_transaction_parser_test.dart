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
  });
}
