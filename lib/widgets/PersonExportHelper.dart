import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../model/PersonIntelModel/PersonIntelModel.dart';

class PersonExportHelper {
  const PersonExportHelper._();

  static String buildAllPersonCopyText(
      PersonIntelModel p, {
        required bool includeFamilyRelation,
      }) {
    final lines = <String>[
      if (p.fullName.isNotEmpty) 'Ad Soyad: ${p.fullName}',
      if (includeFamilyRelation && p.yakini.isNotEmpty) 'Yakını: ${p.yakini}',
      if (p.tc.isNotEmpty) 'TC: ${p.tc}',
      if (p.dogumTarihi.isNotEmpty) 'Doğum Tarihi: ${p.dogumTarihi}',
      if (p.dogumYeri.isNotEmpty) 'Doğum Yeri: ${p.dogumYeri}',
      if (p.cinsiyet.isNotEmpty) 'Cinsiyet: ${p.cinsiyet}',
      if (p.uyruk.isNotEmpty) 'Uyruk: ${p.uyruk}',
      if (p.nufusIl.isNotEmpty || p.nufusIlce.isNotEmpty)
        'Nüfus: ${[p.nufusIl, p.nufusIlce].where((e) => e.isNotEmpty).join(' / ')}',
      if (p.anneAdi.isNotEmpty) 'Anne Adı: ${p.anneAdi}',
      if (p.anneTc.isNotEmpty) 'Anne TC: ${p.anneTc}',
      if (p.babaAdi.isNotEmpty) 'Baba Adı: ${p.babaAdi}',
      if (p.babaTc.isNotEmpty) 'Baba TC: ${p.babaTc}',
      if (p.hasPhones) 'GSM: ${p.telefonlar.join(', ')}',
      if (p.hasAddress)
        'Adres: ${p.adres}${p.adresId.isNotEmpty ? ' [ID: ${p.adresId}]' : ''}',
      if (p.hasSchoolNo) 'Okul No: ${p.okulNo}',
      if (p.engel.isNotEmpty) 'Engel: ${p.engel}',
    ];
    return lines.join('\n');
  }

  static Future<String?> exportCardAsPng({
    required GlobalKey exportCardKey,
    required PersonIntelModel person,
  }) async {
    await WidgetsBinding.instance.endOfFrame;
    final boundary = exportCardKey.currentContext?.findRenderObject()
    as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('Görsel oluşturulamadı.');
    }

    final ui.Image image = await boundary.toImage(pixelRatio: 2.5);
    final ByteData? byteData =
    await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('PNG verisi alınamadı.');
    }

    final Uint8List pngBytes = byteData.buffer.asUint8List();
    final safeName = (person.fullName.isNotEmpty ? person.fullName : person.tc)
        .replaceAll(RegExp(r'[^\w\-ğüşöçıİĞÜŞÖÇ ]'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');
    final fileName = '${safeName.isNotEmpty ? safeName : 'kisi'}_${person.tc}';

    await FileSaver.instance.saveFile(
      name: fileName,
      bytes: pngBytes,
      fileExtension: 'png',
      mimeType: MimeType.png,
    );

    return '$fileName.png';
  }
}