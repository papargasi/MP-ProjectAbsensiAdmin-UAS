<?php

namespace App\Http\Controllers;

use App\Models\Host;
use App\Models\Absen;
use App\Models\gmv;
use Illuminate\Support\Facades\DB;
use Illuminate\Http\Request;
use Carbon\Carbon;

class DashboardController extends Controller
{
    public function getData()
    {
        // Total GMV bulan ini
        $totalGmvBulanIni = (int) gmv::whereMonth('tanggal', now()->month)
            ->whereYear('tanggal', now()->year)
            ->sum('gmv');

        // Semua host yang pernah absen
        $hostsDenganAbsen = Host::whereHas('absens')
            ->select('id_host', 'panggilan')
            ->get()
            ->map(function ($host) {
                return [
                    'id_host' => (int) $host->id_host,
                    'panggilan' => $host->panggilan,
                ];
            })
            ->toArray();

        // Jumlah host aktif (yang punya absen)
        $jumlahHost = count($hostsDenganAbsen);

        // Rekap total durasi absensi bulan ini
        $absenSummary = Absen::join('tbl_host', 'tbl_absen.id_host', '=', 'tbl_host.id_host')
            ->select('tbl_host.panggilan', 'tbl_host.id_host', DB::raw('SUM(tbl_absen.durasi) as total_durasi'))
            ->whereMonth('tbl_absen.tanggal', now()->month)
            ->groupBy('tbl_host.id_host', 'tbl_host.panggilan')
            ->get()
            ->map(function ($item) {
                return [
                    'id_host' => (int) $item->id_host,
                    'panggilan' => $item->panggilan,
                    'total_durasi' => (int) $item->total_durasi,
                ];
            })
            ->toArray();

        // GMV 7 hari terakhir
        $gmv7Hari = gmv::where('tanggal', '>=', now()->subDays(6)->toDateString())
            ->orderBy('tanggal', 'asc')
            ->get(['tanggal', 'gmv'])
            ->map(function ($item) {
                return [
                    'tanggal' => $item->tanggal,
                    'gmv' => (int) $item->gmv,
                ];
            })
            ->toArray();

        // GMV Mingguan dalam 1 bulan
        $startOfMonth = now()->startOfMonth();
        $gmvMingguan = [];

        for ($i = 0; $i < 4; $i++) {
            $start = $startOfMonth->copy()->addDays($i * 7);
            $end = $start->copy()->addDays(6);
            $gmvMingguan[] = [
                'minggu' => $i + 1,
                'gmv' => (int) gmv::whereBetween('tanggal', [$start, $end])->sum('gmv'),
            ];
        }

        // Semua GMV bulan ini (data untuk grafik)
        $allGmv = gmv::whereMonth('tanggal', now()->month)
            ->orderBy('tanggal', 'asc')
            ->get(['tanggal', 'gmv'])
            ->map(function ($item) {
                return [
                    'tanggal' => $item->tanggal,
                    'gmv' => (int) $item->gmv,
                ];
            })
            ->toArray();


        return response()->json([
            'total_gmv_bulan_ini' => $totalGmvBulanIni,
            'jumlah_host' => $jumlahHost,
            'hosts' => $hostsDenganAbsen,
            'absen_summary' => $absenSummary,
            'gmv_7_hari' => $gmv7Hari,
            'gmv_mingguan' => $gmvMingguan,
            'all_gmv' => $allGmv
        ]);
    }

}
