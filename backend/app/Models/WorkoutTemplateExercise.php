<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable([
    'workout_template_id',
    'position',
    'exercise_name',
    'target_sets',
    'target_reps',
    'target_weight_kg',
])]
class WorkoutTemplateExercise extends Model
{
    public function template(): BelongsTo
    {
        return $this->belongsTo(WorkoutTemplate::class, 'workout_template_id');
    }

    protected function casts(): array
    {
        return [
            'position' => 'integer',
            'target_sets' => 'integer',
            'target_reps' => 'integer',
            'target_weight_kg' => 'decimal:2',
        ];
    }
}
