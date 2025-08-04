<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Host extends Model
{
    protected $table = 'tbl_host';
    protected $primaryKey = 'id_host';
    protected $fillable = ['nm_host', 'panggilan', 'norek', 'bank','nohp'];
    
    public function absens()
    {
        return $this->hasMany(Absen::class, 'id_host', 'id_host');
    }
}
