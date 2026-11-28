<?php

namespace App\Service;

/** Dose refusée (pompe non calibrée, quantité ou durée hors bornes) ou impossible. */
final class DosingException extends \RuntimeException
{
}
