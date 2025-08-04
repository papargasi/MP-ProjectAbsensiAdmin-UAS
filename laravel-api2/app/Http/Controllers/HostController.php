<?php

namespace App\Http\Controllers;
use Illuminate\Support\Facades\DB;
use App\Models\Host;
use Illuminate\Http\Request;

class HostController extends Controller
{
    public function index() {
    return response()->json(Host::all());
}

    public function store(Request $request)
    {
        Host::create([
        'nm_host' => $request->nama,
        'panggilan' => $request->panggilan,
        'nohp' => $request->nohp,
        'bank' => $request->bank,
        'norek' => $request->norek,
    ]);
    return response()->json(['message' => 'Host berhasil ditambahkan'], 201);
    }

    


public function show($id) {
    return response()->json(Host::findOrFail($id));
}

public function update(Request $request, $id) {
        $host = Host::findOrFail($id);
        $host->update([
            'nm_host' => $request->nama,
            'panggilan' => $request->panggilan,
            'nohp' => $request->nohp,
            'bank' => $request->bank,
            'norek' => $request->norek,
        ]);

        return response()->json($host);
}

public function destroy($id) {
    // Hapus semua absen yang terkait dengan host ini
    DB::table('tbl_absen')->where('id_host', $id)->delete();

    // Baru hapus host nya
    Host::findOrFail($id)->delete();

    return response()->json(['message' => 'Host & data absen terkait berhasil dihapus']);
}

}
