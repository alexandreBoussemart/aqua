<?php

namespace App\Tests\Unit\Cron;

/** LED d'urgence virtuelle : erreurs actives suivies par les alertes (un arrêt volontaire n'en est pas une). */
final class ActiveErrorsTest extends CronTestCase
{
    public function testOnlyTrackedErrors(): void
    {
        self::assertSame([], $this->tools->states->activeErrors());
        $this->tools->states->set('cuve_osmose', 'state_1', true, 'Cuve eau osmosée - ERREUR - niveau bas');
        $this->tools->states->set('osmolateur', 'state_5', true, 'Osmolateur - off', true); // arrêt volontaire (exclu)
        self::assertSame(['Cuve eau osmosée - ERREUR - niveau bas'], array_column($this->tools->states->activeErrors(), 'message'));
    }
}
