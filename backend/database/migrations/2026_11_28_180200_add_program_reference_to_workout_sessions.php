<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('workout_sessions', function (Blueprint $table) {
            $table->foreignId('user_training_program_id')
                ->nullable()
                ->constrained()
                ->nullOnDelete();
            $table->foreignId('workout_template_id')
                ->nullable()
                ->constrained()
                ->nullOnDelete();
            $table->unsignedTinyInteger('program_day')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('workout_sessions', function (Blueprint $table) {
            $table->dropConstrainedForeignId('user_training_program_id');
            $table->dropConstrainedForeignId('workout_template_id');
            $table->dropColumn('program_day');
        });
    }
};
