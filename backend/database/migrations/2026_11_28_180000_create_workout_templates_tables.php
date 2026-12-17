<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('workout_templates', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('name', 120);
            $table->text('description')->nullable();
            $table->timestamps();
        });

        Schema::create('workout_template_exercises', function (Blueprint $table) {
            $table->id();
            $table->foreignId('workout_template_id')
                ->constrained()
                ->cascadeOnDelete();
            $table->unsignedSmallInteger('position');
            $table->string('exercise_name', 120);
            $table->unsignedSmallInteger('target_sets');
            $table->unsignedSmallInteger('target_reps');
            $table->decimal('target_weight_kg', 8, 2)->nullable();
            $table->timestamps();
            $table->unique(['workout_template_id', 'position']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('workout_template_exercises');
        Schema::dropIfExists('workout_templates');
    }
};
