import 'dart:async';

import '/backend/algolia/serialization_util.dart';
import '/backend/algolia/algolia_manager.dart';
import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ProfissionaisRecord extends FirestoreRecord {
  ProfissionaisRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "nome" field.
  String? _nome;
  String get nome => _nome ?? '';
  bool hasNome() => _nome != null;

  // "categoria" field.
  String? _categoria;
  String get categoria => _categoria ?? '';
  bool hasCategoria() => _categoria != null;

  // "imagem" field.
  String? _imagem;
  String get imagem => _imagem ?? '';
  bool hasImagem() => _imagem != null;

  // "palavraschave" field.
  String? _palavraschave;
  String get palavraschave => _palavraschave ?? '';
  bool hasPalavraschave() => _palavraschave != null;

  // "instagram" field.
  String? _instagram;
  String get instagram => _instagram ?? '';
  bool hasInstagram() => _instagram != null;

  // "website" field.
  String? _website;
  String get website => _website ?? '';
  bool hasWebsite() => _website != null;

  // "local" field.
  String? _local;
  String get local => _local ?? '';
  bool hasLocal() => _local != null;

  // "descricao" field.
  String? _descricao;
  String get descricao => _descricao ?? '';
  bool hasDescricao() => _descricao != null;

  // "telefone" field.
  String? _telefone;
  String get telefone => _telefone ?? '';
  bool hasTelefone() => _telefone != null;

  // "locLatlng" field.
  LatLng? _locLatlng;
  LatLng? get locLatlng => _locLatlng;
  bool hasLocLatlng() => _locLatlng != null;

  // "publico" field.
  bool? _publico;
  bool get publico => _publico ?? false;
  bool hasPublico() => _publico != null;

  // "userref" field.
  DocumentReference? _userref;
  DocumentReference? get userref => _userref;
  bool hasUserref() => _userref != null;

  // "frontpage" field.
  bool? _frontpage;
  bool get frontpage => _frontpage ?? false;
  bool hasFrontpage() => _frontpage != null;

  // "online" field.
  bool? _online;
  bool get online => _online ?? false;
  bool hasOnline() => _online != null;

  // "isFeatured" field.
  bool? _isFeatured;
  bool get isFeatured => _isFeatured ?? false;
  bool hasIsFeatured() => _isFeatured != null;

  // "featuredUntil" field.
  DateTime? _featuredUntil;
  DateTime? get featuredUntil => _featuredUntil;
  bool hasFeaturedUntil() => _featuredUntil != null;

  // "featuredRequested" field.
  bool? _featuredRequested;
  bool get featuredRequested => _featuredRequested ?? false;
  bool hasFeaturedRequested() => _featuredRequested != null;

  // "hasGallery" field.
  bool? _hasGallery;
  bool get hasGallery => _hasGallery ?? false;
  bool hasHasGallery() => _hasGallery != null;

  // "galleryImages" field.
  List<String>? _galleryImages;
  List<String> get galleryImages => _galleryImages ?? const [];
  bool hasGalleryImages() => _galleryImages != null;

  // "region" field.
  String? _region;
  String get region => _region ?? '';
  bool hasRegion() => _region != null;

  // "regionLabel" field.
  String? _regionLabel;
  String get regionLabel => _regionLabel ?? '';
  bool hasRegionLabel() => _regionLabel != null;

  // "businessType" field.
  String? _businessType;
  String get businessType => _businessType ?? '';
  bool hasBusinessType() => _businessType != null;

  // "coverageType" field.
  String? _coverageType;
  String get coverageType => _coverageType ?? '';
  bool hasCoverageType() => _coverageType != null;

  // "planType" field.
  String? _planType;
  String get planType => _planType ?? '';
  bool hasPlanType() => _planType != null;

  // "country" field.
  String? _country;
  String get country => _country ?? '';
  bool hasCountry() => _country != null;

  // "countries" field.
  List<String>? _countries;
  List<String> get countries => _countries ?? const [];
  bool hasCountries() => _countries != null;

  // "regions" field.
  List<String>? _regions;
  List<String> get regions => _regions ?? const [];
  bool hasRegions() => _regions != null;

  void _initializeFields() {
    _nome = snapshotData['nome'] as String?;
    _categoria = snapshotData['categoria'] as String?;
    _imagem = snapshotData['imagem'] as String?;
    _palavraschave = snapshotData['palavraschave'] as String?;
    _instagram = snapshotData['instagram'] as String?;
    _website = snapshotData['website'] as String?;
    _local = snapshotData['local'] as String?;
    _descricao = snapshotData['descricao'] as String?;
    _telefone = snapshotData['telefone'] as String?;
    _locLatlng = snapshotData['locLatlng'] as LatLng?;
    _publico = snapshotData['publico'] as bool?;
    _userref = snapshotData['userref'] as DocumentReference?;
    _frontpage = snapshotData['frontpage'] as bool?;
    _online = snapshotData['online'] as bool?;
    _isFeatured = snapshotData['isFeatured'] as bool?;
    _featuredUntil = snapshotData['featuredUntil'] as DateTime?;
    _featuredRequested = snapshotData['featuredRequested'] as bool?;
    _hasGallery = snapshotData['hasGallery'] as bool?;
    _galleryImages = getDataList(snapshotData['galleryImages']);
    _region = snapshotData['region'] as String?;
    _regionLabel = snapshotData['regionLabel'] as String?;
    _businessType = snapshotData['businessType'] as String?;
    _coverageType = snapshotData['coverageType'] as String?;
    _planType = snapshotData['planType'] as String?;
    _country = snapshotData['country'] as String?;
    _countries = getDataList(snapshotData['countries']);
    _regions = getDataList(snapshotData['regions']);
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('Profissionais');

  static Stream<ProfissionaisRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ProfissionaisRecord.fromSnapshot(s));

  static Future<ProfissionaisRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ProfissionaisRecord.fromSnapshot(s));

  static ProfissionaisRecord fromSnapshot(DocumentSnapshot snapshot) =>
      ProfissionaisRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ProfissionaisRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ProfissionaisRecord._(reference, mapFromFirestore(data));

  static ProfissionaisRecord fromAlgolia(AlgoliaObjectSnapshot snapshot) =>
      ProfissionaisRecord.getDocumentFromData(
        {
          'nome': snapshot.data['nome'],
          'categoria': snapshot.data['categoria'],
          'imagem': snapshot.data['imagem'],
          'palavraschave': snapshot.data['palavraschave'],
          'instagram': snapshot.data['instagram'],
          'website': snapshot.data['website'],
          'local': snapshot.data['local'],
          'descricao': snapshot.data['descricao'],
          'telefone': snapshot.data['telefone'],
          'locLatlng': convertAlgoliaParam(
            snapshot.data,
            ParamType.LatLng,
            false,
          ),
          'publico': snapshot.data['publico'],
          'userref': convertAlgoliaParam(
            snapshot.data['userref'],
            ParamType.DocumentReference,
            false,
          ),
          'frontpage': snapshot.data['frontpage'],
          'online': snapshot.data['online'],
          'isFeatured': snapshot.data['isFeatured'],
          'featuredUntil': convertAlgoliaParam(
            snapshot.data['featuredUntil'],
            ParamType.DateTime,
            false,
          ),
          'featuredRequested': snapshot.data['featuredRequested'],
          'hasGallery': snapshot.data['hasGallery'],
          'galleryImages': getDataList(snapshot.data['galleryImages']),
          'region': snapshot.data['region'],
          'regionLabel': snapshot.data['regionLabel'],
          'businessType': snapshot.data['businessType'],
          'coverageType': snapshot.data['coverageType'],
          'planType': snapshot.data['planType'],
          'country': snapshot.data['country'],
          'countries': getDataList(snapshot.data['countries']),
          'regions': getDataList(snapshot.data['regions']),
        },
        ProfissionaisRecord.collection.doc(snapshot.objectID),
      );

  static Future<List<ProfissionaisRecord>> search({
    String? term,
    FutureOr<LatLng>? location,
    int? maxResults,
    double? searchRadiusMeters,
    bool useCache = false,
  }) =>
      FFAlgoliaManager.instance
          .algoliaQuery(
            index: 'Profissionais',
            term: term,
            maxResults: maxResults,
            location: location,
            searchRadiusMeters: searchRadiusMeters,
            useCache: useCache,
          )
          .then((r) => r.map(fromAlgolia).toList());

  @override
  String toString() =>
      'ProfissionaisRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ProfissionaisRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createProfissionaisRecordData({
  String? nome,
  String? categoria,
  String? imagem,
  String? palavraschave,
  String? instagram,
  String? website,
  String? local,
  String? descricao,
  String? telefone,
  LatLng? locLatlng,
  bool? publico,
  DocumentReference? userref,
  bool? frontpage,
  bool? online,
  bool? isFeatured,
  DateTime? featuredUntil,
  bool? featuredRequested,
  bool? hasGallery,
  List<String>? galleryImages,
  String? region,
  String? regionLabel,
  String? businessType,
  String? coverageType,
  String? planType,
  String? country,
  List<String>? countries,
  List<String>? regions,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'nome': nome,
      'categoria': categoria,
      'imagem': imagem,
      'palavraschave': palavraschave,
      'instagram': instagram,
      'website': website,
      'local': local,
      'descricao': descricao,
      'telefone': telefone,
      'locLatlng': locLatlng,
      'publico': publico,
      'userref': userref,
      'frontpage': frontpage,
      'online': online,
      'isFeatured': isFeatured,
      'featuredUntil': featuredUntil,
      'featuredRequested': featuredRequested,
      'hasGallery': hasGallery,
      'galleryImages': galleryImages,
      'region': region,
      'regionLabel': regionLabel,
      'businessType': businessType,
      'coverageType': coverageType,
      'planType': planType,
      'country': country,
      'countries': countries,
      'regions': regions,
    }.withoutNulls,
  );

  return firestoreData;
}

class ProfissionaisRecordDocumentEquality
    implements Equality<ProfissionaisRecord> {
  const ProfissionaisRecordDocumentEquality();

  @override
  bool equals(ProfissionaisRecord? e1, ProfissionaisRecord? e2) {
    const listEquality = ListEquality();
    return e1?.nome == e2?.nome &&
        e1?.categoria == e2?.categoria &&
        e1?.imagem == e2?.imagem &&
        e1?.palavraschave == e2?.palavraschave &&
        e1?.instagram == e2?.instagram &&
        e1?.website == e2?.website &&
        e1?.local == e2?.local &&
        e1?.descricao == e2?.descricao &&
        e1?.telefone == e2?.telefone &&
        e1?.locLatlng == e2?.locLatlng &&
        e1?.publico == e2?.publico &&
        e1?.userref == e2?.userref &&
        e1?.frontpage == e2?.frontpage &&
        e1?.online == e2?.online &&
        e1?.isFeatured == e2?.isFeatured &&
        e1?.featuredUntil == e2?.featuredUntil &&
        e1?.featuredRequested == e2?.featuredRequested &&
        e1?.hasGallery == e2?.hasGallery &&
        listEquality.equals(e1?.galleryImages, e2?.galleryImages) &&
        e1?.region == e2?.region &&
        e1?.regionLabel == e2?.regionLabel &&
        e1?.businessType == e2?.businessType &&
        e1?.coverageType == e2?.coverageType &&
        e1?.planType == e2?.planType &&
        e1?.country == e2?.country &&
        listEquality.equals(e1?.countries, e2?.countries) &&
        listEquality.equals(e1?.regions, e2?.regions);
  }

  @override
  int hash(ProfissionaisRecord? e) => const ListEquality().hash([
        e?.nome,
        e?.categoria,
        e?.imagem,
        e?.palavraschave,
        e?.instagram,
        e?.website,
        e?.local,
        e?.descricao,
        e?.telefone,
        e?.locLatlng,
        e?.publico,
        e?.userref,
        e?.frontpage,
        e?.online,
        e?.isFeatured,
        e?.featuredUntil,
        e?.featuredRequested,
        e?.hasGallery,
        e?.galleryImages,
        e?.region,
        e?.regionLabel,
        e?.businessType,
        e?.coverageType,
        e?.planType,
        e?.country,
        e?.countries,
        e?.regions,
      ]);

  @override
  bool isValidKey(Object? o) => o is ProfissionaisRecord;
}
