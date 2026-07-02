import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class AssinaturasRecord extends FirestoreRecord {
  AssinaturasRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "ID_assinatura" field.
  String? _iDAssinatura;
  String get iDAssinatura => _iDAssinatura ?? '';
  bool hasIDAssinatura() => _iDAssinatura != null;

  // "Data" field.
  DateTime? _data;
  DateTime? get data => _data;
  bool hasData() => _data != null;

  // "FotoAssinatura" field.
  String? _fotoAssinatura;
  String get fotoAssinatura => _fotoAssinatura ?? '';
  bool hasFotoAssinatura() => _fotoAssinatura != null;

  // "NomeAssinatura" field.
  String? _nomeAssinatura;
  String get nomeAssinatura => _nomeAssinatura ?? '';
  bool hasNomeAssinatura() => _nomeAssinatura != null;

  // "userRef" field.
  DocumentReference? _userRef;
  DocumentReference? get userRef => _userRef;
  bool hasUserRef() => _userRef != null;

  // "customer" field.
  String? _customer;
  String get customer => _customer ?? '';
  bool hasCustomer() => _customer != null;

  // "sub_assinatura" field.
  String? _subAssinatura;
  String get subAssinatura => _subAssinatura ?? '';
  bool hasSubAssinatura() => _subAssinatura != null;

  // "status_assinatura" field.
  String? _statusAssinatura;
  String get statusAssinatura => _statusAssinatura ?? '';
  bool hasStatusAssinatura() => _statusAssinatura != null;

  // "status_pagamento" field.
  String? _statusPagamento;
  String get statusPagamento => _statusPagamento ?? '';
  bool hasStatusPagamento() => _statusPagamento != null;

  // "email" field.
  String? _email;
  String get email => _email ?? '';
  bool hasEmail() => _email != null;

  // "API_Price_assinatura" field.
  String? _aPIPriceAssinatura;
  String get aPIPriceAssinatura => _aPIPriceAssinatura ?? '';
  bool hasAPIPriceAssinatura() => _aPIPriceAssinatura != null;

  void _initializeFields() {
    _iDAssinatura = snapshotData['ID_assinatura'] as String?;
    _data = snapshotData['Data'] as DateTime?;
    _fotoAssinatura = snapshotData['FotoAssinatura'] as String?;
    _nomeAssinatura = snapshotData['NomeAssinatura'] as String?;
    _userRef = snapshotData['userRef'] as DocumentReference?;
    _customer = snapshotData['customer'] as String?;
    _subAssinatura = snapshotData['sub_assinatura'] as String?;
    _statusAssinatura = snapshotData['status_assinatura'] as String?;
    _statusPagamento = snapshotData['status_pagamento'] as String?;
    _email = snapshotData['email'] as String?;
    _aPIPriceAssinatura = snapshotData['API_Price_assinatura'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('Assinaturas');

  static Stream<AssinaturasRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => AssinaturasRecord.fromSnapshot(s));

  static Future<AssinaturasRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => AssinaturasRecord.fromSnapshot(s));

  static AssinaturasRecord fromSnapshot(DocumentSnapshot snapshot) =>
      AssinaturasRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static AssinaturasRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      AssinaturasRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'AssinaturasRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is AssinaturasRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createAssinaturasRecordData({
  String? iDAssinatura,
  DateTime? data,
  String? fotoAssinatura,
  String? nomeAssinatura,
  DocumentReference? userRef,
  String? customer,
  String? subAssinatura,
  String? statusAssinatura,
  String? statusPagamento,
  String? email,
  String? aPIPriceAssinatura,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'ID_assinatura': iDAssinatura,
      'Data': data,
      'FotoAssinatura': fotoAssinatura,
      'NomeAssinatura': nomeAssinatura,
      'userRef': userRef,
      'customer': customer,
      'sub_assinatura': subAssinatura,
      'status_assinatura': statusAssinatura,
      'status_pagamento': statusPagamento,
      'email': email,
      'API_Price_assinatura': aPIPriceAssinatura,
    }.withoutNulls,
  );

  return firestoreData;
}

class AssinaturasRecordDocumentEquality implements Equality<AssinaturasRecord> {
  const AssinaturasRecordDocumentEquality();

  @override
  bool equals(AssinaturasRecord? e1, AssinaturasRecord? e2) {
    return e1?.iDAssinatura == e2?.iDAssinatura &&
        e1?.data == e2?.data &&
        e1?.fotoAssinatura == e2?.fotoAssinatura &&
        e1?.nomeAssinatura == e2?.nomeAssinatura &&
        e1?.userRef == e2?.userRef &&
        e1?.customer == e2?.customer &&
        e1?.subAssinatura == e2?.subAssinatura &&
        e1?.statusAssinatura == e2?.statusAssinatura &&
        e1?.statusPagamento == e2?.statusPagamento &&
        e1?.email == e2?.email &&
        e1?.aPIPriceAssinatura == e2?.aPIPriceAssinatura;
  }

  @override
  int hash(AssinaturasRecord? e) => const ListEquality().hash([
        e?.iDAssinatura,
        e?.data,
        e?.fotoAssinatura,
        e?.nomeAssinatura,
        e?.userRef,
        e?.customer,
        e?.subAssinatura,
        e?.statusAssinatura,
        e?.statusPagamento,
        e?.email,
        e?.aPIPriceAssinatura
      ]);

  @override
  bool isValidKey(Object? o) => o is AssinaturasRecord;
}
