<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('tbl_absen', function (Blueprint $table) {
            $table->bigIncrements('id_absen');
            $table->unsignedBigInteger('id_host');
            $table->date('tanggal');
            $table->integer('status');
            $table->integer('durasi');
            $table->timestamps();

            $table->foreign('id_host')->references('id_host')->on('tbl_host')->onDelete('cascade');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('tbl_absen');
    }
};
