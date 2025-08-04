import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';

class DBHelper {
  static Database? _database;

  static Future<Database> get database async {
    _database ??= await initDB();
    return _database!;
  }

  static Future<Database> initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'msub0702.db');

    return await openDatabase(path, version: 1, onCreate: (db, version) async {
      // Aktifkan foreign key support
      await db.execute('PRAGMA foreign_keys = ON');

      await db.execute('''
      CREATE TABLE tbl_penggajihan (
        id_gaji INTEGER PRIMARY KEY AUTOINCREMENT,
        id_host INTEGER,
        bulan TEXT,
        tahun TEXT,
        total_durasi INTEGER,
        total_gaji INTEGER,
        tanggal_cetak TEXT,
        FOREIGN KEY (id_host) REFERENCES tbl_host(id_host) ON DELETE CASCADE
      )
    ''');

      // Tabel tbl_host
      await db.execute('''
        CREATE TABLE tbl_host (
          id_host INTEGER PRIMARY KEY AUTOINCREMENT,
          nama TEXT,
          panggilan TEXT,
          nohp TEXT,
          bank TEXT,
          norek TEXT
        )
      ''');

      // Tabel tbl_absen
      await db.execute('''
        CREATE TABLE tbl_absen (
          id_absen INTEGER PRIMARY KEY AUTOINCREMENT,
          id_host INTEGER,
          tanggal TEXT,
          durasi INTEGER,
          status TEXT,
          FOREIGN KEY (id_host) REFERENCES tbl_host(id_host) ON DELETE CASCADE
        )
      ''');

      // Tabel tbl_gmv
      await db.execute('''
        CREATE TABLE tbl_gmv (
          id_gmv INTEGER PRIMARY KEY AUTOINCREMENT,
          tanggal TEXT,
          gmv INTEGER
        )
      ''');
    });
  }

  // -------------------- FUNGSI CRUD CONTOH --------------------

  // Insert host
  static Future<int> insertHost({
    required String nama,
    required String panggilan,
    required String nohp,
    required String bank,
    required String norek,
  }) async {
    final db = await database;
    return await db.insert('tbl_host', {
      'nama': nama,
      'panggilan': panggilan,
      'nohp': nohp,
      'bank': bank,
      'norek': norek,
    });
  }

  // Insert absen

  static Future<void> insertAbsen(Map<String, dynamic> data) async {
  final db = await DBHelper.database;
  await db.insert('tbl_absen', data);
}


  // Insert GMV
  static Future<int> insertGMV({
    required String tanggal,
    required int gmv,
  }) async {
    final db = await database;
    return await db.insert('tbl_gmv', {
      'tanggal': tanggal,
      'gmv': gmv,
    });
  }

  // Contoh ambil semua host
  static Future<List<Map<String, dynamic>>> getAllHosts() async {
    final db = await database;
    return await db.query('tbl_host');
  }

  // Contoh ambil semua absen
  static Future<List<Map<String, dynamic>>> getAllAbsensi() async {
    final db = await database;
    return await db.query('tbl_absen');
  }

  // Contoh ambil semua GMV
  static Future<List<Map<String, dynamic>>> getAllGMV() async {
    final db = await database;
    return await db.query('tbl_gmv');
  }

static Future<List<Map<String, dynamic>>> getGMVBulanIni() async {
  final db = await DBHelper.database;
  final now = DateTime.now();
  final bulan = now.month.toString().padLeft(2, '0');
  final tahun = now.year.toString();

  return await db.query(
    'tbl_gmv',
    where: "strftime('%m', tanggal) = ? AND strftime('%Y', tanggal) = ?",
    whereArgs: [bulan, tahun],
  );
}
static Future<List<Map<String, dynamic>>> getGMVLatestWeek() async {
  final db = await DBHelper.database;

  return await db.rawQuery('''
    SELECT * FROM tbl_gmv
    WHERE DATE(tanggal) BETWEEN DATE('now', '-6 days') AND DATE('now')
    ORDER BY tanggal DESC
  ''');
}
static Future<List<Map<String, dynamic>>> getGMVFirstWeek() async {
  final db = await DBHelper.database;
  final now = DateTime.now();
  final bulanIni = DateFormat('yyyy-MM').format(now);

  return await db.rawQuery('''
    SELECT * FROM tbl_gmv
    WHERE tanggal BETWEEN '$bulanIni-01' AND '$bulanIni-07'
    ORDER BY tanggal DESC
  ''');
}

static Future<List<Map<String, dynamic>>> getGMVSecondWeek() async {
  final db = await DBHelper.database;
  final now = DateTime.now();
  final bulanIni = DateFormat('yyyy-MM').format(now);

  return await db.rawQuery('''
    SELECT * FROM tbl_gmv
    WHERE tanggal BETWEEN '$bulanIni-08' AND '$bulanIni-14'
    ORDER BY tanggal DESC
  ''');
}

static Future<List<Map<String, dynamic>>> getGMVThirdWeek() async {
  final db = await DBHelper.database;
  final now = DateTime.now();
  final bulanIni = DateFormat('yyyy-MM').format(now);

  return await db.rawQuery('''
    SELECT * FROM tbl_gmv
    WHERE tanggal BETWEEN '$bulanIni-15' AND '$bulanIni-21'
    ORDER BY tanggal DESC
  ''');
}

static Future<List<Map<String, dynamic>>> getGMVFourthWeek() async {
  final db = await DBHelper.database;
  final now = DateTime.now();

  // Cari hari terakhir bulan ini
  final lastDay = DateTime(now.year, now.month + 1, 0).day;
  final bulanIni = DateFormat('yyyy-MM').format(now);

  return await db.rawQuery('''
    SELECT * FROM tbl_gmv
    WHERE tanggal BETWEEN '$bulanIni-22' AND '$bulanIni-$lastDay'
    ORDER BY tanggal DESC
  ''');
}

static Future<List<Map<String, dynamic>>> getAllAbsensiWithHost() async {
  final db = await DBHelper.database;

  return await db.rawQuery('''
    SELECT 
      a.id_absen,
      a.tanggal,
      a.durasi,
      a.status,
      h.id_host,
      h.panggilan
    FROM tbl_host h
    LEFT JOIN tbl_absen a ON a.id_host = h.id_host
    ORDER BY h.panggilan, a.tanggal DESC
  ''');
}

static Future<List<Map<String, dynamic>>> getAbsensiByHost(int idHost) async {
  final db = await DBHelper.database  ;
  return db.query(
    'tbl_absen',
    where: 'id_host = ?',
    whereArgs: [idHost],
    orderBy: 'tanggal ASC', // <-- Urut berdasarkan tanggal naik
  );
}

static Future<int> getTotalDurasiHost(int idHost) async {
  final db = await DBHelper.database;
  final result = await db.rawQuery('''
    SELECT SUM(durasi) as total_durasi
    FROM tbl_absen
    WHERE id_host = ? AND status = '1'
  ''', [idHost]);

  final total = result.first['total_durasi'];
  return total != null ? total as int : 0;
}



static Future<Map<String, dynamic>?> getHostById(int id) async {
  final db = await database;
  final result = await db.query('tbl_host', where: 'id_host = ?', whereArgs: [id]);
  return result.isNotEmpty ? result.first : null;
}

static Future<void> deleteAbsenById(int idAbsen) async {
  final db = await database;
  await db.delete(
    'tbl_absen',
    where: 'id_absen = ?',
    whereArgs: [idAbsen],
  );
}

  // Ambil data absen berdasarkan ID
static Future<Map<String, dynamic>?> getAbsensiById(int idAbsen) async {
  final db = await DBHelper.database;
  final result = await db.query(
    'tbl_absen',
    where: 'id_absen = ?',
    whereArgs: [idAbsen],
  );
  if (result.isNotEmpty) {
    return result.first;
  }
  return null;
}

static Future<bool> isGajiSudahDicetak(int idHost, String bulan, String tahun) async {
  final db = await database;
  final result = await db.query(
    'tbl_penggajihan',
    where: 'id_host = ? AND bulan = ? AND tahun = ?',
    whereArgs: [idHost, bulan, tahun],
  );
  return result.isNotEmpty;
}

static Future<void> insertPenggajihan({
  required int idHost,
  required String bulan,
  required String tahun,
  required int totalDurasi,
  required int totalGaji,
}) async {
  final db = await database;
  await db.insert('tbl_penggajihan', {
    'id_host': idHost,
    'bulan': bulan,
    'tahun': tahun,
    'total_durasi': totalDurasi,
    'total_gaji': totalGaji,
    'tanggal_cetak': DateTime.now().toIso8601String(),
  });
}

static Future<List<Map<String, dynamic>>> getDurasiGajiPerHost(String bulan, String tahun) async {
  final db = await database;
  return await db.rawQuery('''
    SELECT h.*, 
           IFNULL(SUM(a.durasi), 0) as total_durasi
    FROM tbl_host h
    LEFT JOIN tbl_absen a ON a.id_host = h.id_host 
      AND a.status = '1'
      AND strftime('%m', a.tanggal) = ?
      AND strftime('%Y', a.tanggal) = ?
    GROUP BY h.id_host
  ''', [bulan, tahun]);
}


// Update data absen berdasarkan ID
static Future<int> updateAbsensi(int idAbsen, Map<String, dynamic> data) async {
  final db = await DBHelper.database;
  return await db.update(
    'tbl_absen',
    data,
    where: 'id_absen = ?',
    whereArgs: [idAbsen],
  );
}








//========DELETE =========//
// Fungsi delete host berdasarkan id
static Future<void> deleteHost(int id) async {
  final db = await database;
  await db.delete(
    'tbl_host',
    where: 'id_host = ?',
    whereArgs: [id],
  );
}

// Update host
static Future<int> updateHost({
  required int id,
  required String nama,
  required String panggilan,
  required String nohp,
  required String bank,
  required String norek,
}) async {
  final db = await database;
  return await db.update(
    'tbl_host',
    {
      'nama': nama,
      'panggilan': panggilan,
      'nohp': nohp,
      'bank': bank,
      'norek': norek,
    },
    where: 'id_host = ?',
    whereArgs: [id],
  );
}

// Update GMV
static Future<int> updateGMV({
  required int id,
  required String tanggal,
  required int gmv,
}) async {
  final db = await database;
  return await db.update(
    'tbl_gmv',
    {
      'tanggal': tanggal,
      'gmv': gmv,
    },
    where: 'id_gmv = ?',
    whereArgs: [id],
  );
}

// Delete GMV
static Future<int> deleteGMV(int id) async {
  final db = await database;
  return await db.delete(
    'tbl_gmv',
    where: 'id_gmv = ?',
    whereArgs: [id],
  );
}



}



