import 'package:ibirapay_pdv/db.dart';

/// Most tests are about a sale, not about the caixa: they sell inside a shift of "Teste".
Future<int> openTestShift(AppDb db, {int floatCents = 0}) async =>
    db.openShift(await db.addAttendant('Teste'), floatCents);
