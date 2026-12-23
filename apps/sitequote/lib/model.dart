import 'package:site_core/site_core.dart';

class LineItem {
  LineItem({this.desc = '', this.unit = '', this.qty = 1, this.rate = 0});
  String desc;
  String unit;
  double qty;
  double rate;
  double get total => qty * rate;

  Map<String, dynamic> toJson() => {'d': desc, 'u': unit, 'q': qty, 'r': rate};
  static LineItem fromJson(Map<String, dynamic> j) => LineItem(
      desc: j['d'] as String? ?? '',
      unit: j['u'] as String? ?? '',
      qty: (j['q'] as num?)?.toDouble() ?? 0,
      rate: (j['r'] as num?)?.toDouble() ?? 0);
}

enum DocKind { quote, invoice }

class QuoteDoc {
  QuoteDoc({
    required this.id,
    required this.kind,
    required this.number,
    required this.date,
    required this.currency,
    this.client = '',
    this.clientPhone = '',
    this.project = '',
    List<LineItem>? items,
    this.discountPct = 0,
    this.vatPct = 0,
    this.notes = '',
    this.validDays = 15,
  }) : items = items ?? [];

  final String id;
  DocKind kind;
  String number;
  DateTime date;

  /// Kept with the document, so it does not change when another currency is
  /// chosen for new ones.
  String currency;
  String client;
  String clientPhone;
  String project;
  List<LineItem> items;
  double discountPct;
  double vatPct;
  String notes;
  int validDays;

  /// Every amount is rounded to the currency, so the printed ones add up.
  double lineTotal(LineItem i) => roundMoney(i.total, currency);
  double get subtotal => items.fold(0, (s, i) => s + lineTotal(i));
  double get discount => roundMoney(subtotal * discountPct / 100, currency);
  double get taxable => subtotal - discount;
  double get vat => roundMoney(taxable * vatPct / 100, currency);
  double get total => taxable + vat;

  Map<String, dynamic> toJson() => {
        'id': id, 'k': kind.name, 'n': number, 'dt': date.toIso8601String(), 'cur': currency,
        'c': client, 'cp': clientPhone, 'p': project,
        'i': items.map((e) => e.toJson()).toList(),
        'dp': discountPct, 'vp': vatPct, 'no': notes, 'vd': validDays,
      };

  static QuoteDoc fromJson(Map<String, dynamic> j) => QuoteDoc(
        id: j['id'] as String,
        kind: j['k'] == 'invoice' ? DocKind.invoice : DocKind.quote,
        number: j['n'] as String? ?? '',
        date: DateTime.tryParse(j['dt'] as String? ?? '') ?? DateTime.now(),
        currency: j['cur'] as String? ?? Settings.instance.currency,
        client: j['c'] as String? ?? '',
        clientPhone: j['cp'] as String? ?? '',
        project: j['p'] as String? ?? '',
        items: ((j['i'] as List?) ?? []).map((e) => LineItem.fromJson(e as Map<String, dynamic>)).toList(),
        discountPct: (j['dp'] as num?)?.toDouble() ?? 0,
        vatPct: (j['vp'] as num?)?.toDouble() ?? 0,
        notes: j['no'] as String? ?? '',
        validDays: (j['vd'] as num?)?.toInt() ?? 15,
      );
}

class Company {
  Company({
    this.name = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.taxNo = '',
    this.vatPct = 0,
    this.terms = '',
    this.logoB64,
  });
  String name, phone, email, address, taxNo, terms;
  double vatPct;
  String? logoB64;

  Map<String, dynamic> toJson() => {
        'n': name, 'p': phone, 'e': email, 'a': address, 't': taxNo,
        'v': vatPct, 'tr': terms, 'l': logoB64,
      };
  static Company fromJson(Map<String, dynamic>? j) => j == null
      ? Company()
      : Company(
          name: j['n'] as String? ?? '',
          phone: j['p'] as String? ?? '',
          email: j['e'] as String? ?? '',
          address: j['a'] as String? ?? '',
          taxNo: j['t'] as String? ?? '',
          vatPct: (j['v'] as num?)?.toDouble() ?? 0,
          terms: j['tr'] as String? ?? '',
          logoB64: j['l'] as String?,
        );
}

/// Saved library item the user reuses across quotes.
class LibItem {
  LibItem(this.desc, this.unit, this.rate, this.currency);
  String desc, unit, currency;
  double rate;
  Map<String, dynamic> toJson() => {'d': desc, 'u': unit, 'r': rate, 'c': currency};
  static LibItem fromJson(Map<String, dynamic> j) =>
      LibItem(j['d'] as String? ?? '', j['u'] as String? ?? '', (j['r'] as num?)?.toDouble() ?? 0, j['c'] as String? ?? Settings.instance.currency);
}

class Repo {
  static const _docs = JsonStore('sq_docs');
  static const _company = JsonStore('sq_company');
  static const _lib = JsonStore('sq_library');

  /// Up to version 1.0.4 the currency was part of the company profile and all
  /// documents followed it. Writes it into the documents and library items made
  /// then, so they keep it.
  static Future<void> migrate() async {
    final company = _company.loadObject();
    final old = company?['c'] as String? ?? 'USD';
    for (final (store, key) in [(_docs, 'cur'), (_lib, 'c')]) {
      final all = store.load();
      if (all.every((j) => j[key] != null)) continue;
      await store.save([for (final j in all) {...j, key: j[key] ?? old}]);
    }
    if (company?['c'] != null) {
      Settings.instance.currency = old;
      await _company.saveObject(company!..remove('c'));
    }
  }

  static List<QuoteDoc> docs() =>
      _docs.load().map(QuoteDoc.fromJson).toList()..sort((a, b) => b.date.compareTo(a.date));

  static Future<void> saveDoc(QuoteDoc d) async {
    final all = docs().where((x) => x.id != d.id).toList()..add(d);
    await _docs.save(all.map((e) => e.toJson()).toList());
  }

  static Future<void> deleteDoc(String id) async =>
      _docs.save(docs().where((x) => x.id != id).map((e) => e.toJson()).toList());

  static Company company() => Company.fromJson(_company.loadObject());
  static Future<void> saveCompany(Company c) => _company.saveObject(c.toJson());

  static List<LibItem> library() => _lib.load().map(LibItem.fromJson).toList();
  static Future<void> saveLibrary(List<LibItem> l) => _lib.save(l.map((e) => e.toJson()).toList());

  static String nextNumber(DocKind k) {
    final prefix = k == DocKind.quote ? 'Q' : 'INV';
    final key = 'sq_seq_${k.name}';
    final n = Settings.instance.getInt(key) + 1;
    Settings.instance.setInt(key, n);
    return '$prefix-${DateTime.now().year}-${n.toString().padLeft(4, '0')}';
  }
}
