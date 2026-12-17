<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('user_training_programs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('program_key', 40);
            $table->json('schedule');
            $table->boolean('is_active')->default(true);
            $table->date('starts_on');
            $table->timestamps();
            $table->unique(['user_id', 'program_key']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('user_training_programs');
    }
};
