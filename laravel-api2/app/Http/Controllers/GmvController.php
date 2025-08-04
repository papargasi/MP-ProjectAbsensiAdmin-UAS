<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\gmv;
use Illuminate\Support\Facades\DB;

class GmvController extends Controller
{
    // ✅ Ambil semua data GMV
    public function index()
    {
        $gmvs = DB::table('tbl_gmv')->get();

        // Pastikan nilai GMV berupa desimal
        $gmvs = $gmvs->map(function ($item) {
            $item->gmv = (double) $item->gmv;
            return $item;
        });

        return response()->json($gmvs);
    }

    // ✅ Tambah data GMV
    public function store(Request $request)
    {
        $validated = $request->validate([
            'tanggal' => 'required|date',
            'gmv' => 'required|numeric',
        ]);

        gmv::create([
            'tanggal' => $validated['tanggal'],
            'gmv' => $validated['gmv'],
        ]);

        return response()->json(['success' => true, 'message' => 'Data GMV berhasil ditambahkan']);
    }

    // ✅ Update data GMV
    public function update(Request $request, $id)
    {
        $validated = $request->validate([
            'tanggal' => 'required|date',
            'gmv' => 'required|numeric',
        ]);

        $gmv = gmv::findOrFail($id);
        $gmv->update([
            'tanggal' => $validated['tanggal'],
            'gmv' => $validated['gmv'],
        ]);

        return response()->json(['success' => true, 'message' => 'Data GMV berhasil diupdate']);
    }

    // ✅ Hapus data GMV
    public function destroy($id)
    {
        $gmv = gmv::findOrFail($id);
        $gmv->delete();

        return response()->json(['success' => true, 'message' => 'Data GMV berhasil dihapus']);
    }
}
