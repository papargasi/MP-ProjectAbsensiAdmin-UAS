<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class gmv extends Model
{
    protected $table = 'tbl_gmv'; 
    protected $primaryKey = 'id_gmv'; 
    protected $fillable = [ 'gmv','tanggal' ];
}
