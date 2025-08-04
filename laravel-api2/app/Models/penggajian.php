<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class penggajian extends Model
{
    protected $table = 'tbl_penggajian'; 
    protected $primaryKey = 'id_gaji'; 
    protected $fillable = [ 'id_host','total_durasi','total_gaji','bulan','tahun','tanggal_cetak' ];
}
