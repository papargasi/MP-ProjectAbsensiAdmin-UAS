<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Absen;
use App\Models\Host;
use Illuminate\Support\Facades\DB;

class AbsenController extends Controller
{
    public function index()
    {
    $absens = DB::table('tbl_absen')
        ->join('tbl_host', 'tbl_absen.id_host', '=', 'tbl_host.id_host')
        ->select('tbl_absen.*', 'tbl_host.panggilan')
        ->get();

    return response()->json($absens);
    }

    public function store(Request $request)
    {
        // Validasi data yang dikirim dari Flutter / Postman
        $validated = $request->validate([
            'id_host' => 'required|exists:tbl_host,id_host',
            'tanggal' => 'required|date',
            'status' => 'required|integer',
            'durasi' => 'required|integer',
        ]);

        // Insert data ke tabel tbl_absen
        $absen = Absen::create($validated);

        return response()->json(['message' => 'Absen berhasil disimpan'], 201);
    }

    // AbsenController.php
    public function destroy($id)
    {
        $absen = Absen::findOrFail($id);
        $absen->delete();

        return response()->json(['message' => 'Absen berhasil dihapus'], 200);
    }

    public function update(Request $request, $id)
{
    // Validasi data yang dikirim dari Flutter / Postman
    $validated = $request->validate([
        'tanggal' => 'required|date',
        'status' => 'required|integer',
        'durasi' => 'required|integer',
    ]);

    // Cari data absen berdasarkan ID
    $absen = Absen::findOrFail($id);

    // Update data absen
    $absen->update($validated);

    return response()->json(['message' => 'Absen berhasil diupdate'], 200);
}


}
