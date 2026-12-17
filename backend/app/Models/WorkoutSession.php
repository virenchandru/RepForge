<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable([
    'title',
    'photo_path',
    'published_at',
    'user_training_program_id',
    'workout_template_id',
    'program_day',
])]
class WorkoutSession extends Model
{
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function entries(): HasMany
    {
        return $this->hasMany(WorkoutEntry::class)->orderBy('id');
    }

    public function trainingProgram(): BelongsTo
    {
        return $this->belongsTo(UserTrainingProgram::class, 'user_training_program_id');
    }

    public function template(): BelongsTo
    {
        return $this->belongsTo(WorkoutTemplate::class, 'workout_template_id');
    }

    protected function casts(): array
    {
        return [
            'published_at' => 'datetime',
            'program_day' => 'integer',
        ];
    }
}
