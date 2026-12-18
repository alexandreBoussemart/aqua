<?php

namespace App\Controller;

use App\Repository\ApiTokenRepository;
use App\Service\Urgency;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

/**
 * Accès en lecture seule pour Home Assistant, sans connexion mais avec le jeton secret
 * (en-tête « Authorization: Bearer … » uniquement : un jeton passé dans l'URL finirait en clair dans les logs d'Apache)
 * : état de l'aquarium et phrase à lire.
 */
final class ApiController extends AbstractController
{
    #[Route('/api/etat', name: 'api_state', methods: ['GET'])]
    public function state(Request $request, ApiTokenRepository $tokens, Urgency $urgency): Response
    {
        $header = (string)$request->headers->get('Authorization', '');
        $token = str_starts_with($header, 'Bearer ') ? substr($header, 7) : '';
        if (!$tokens->isValid(trim($token))) {
            return $this->json(['error' => 'jeton invalide'], Response::HTTP_UNAUTHORIZED);
        }

        return $this->json($urgency->report(), Response::HTTP_OK, ['Cache-Control' => 'no-store']);
    }
}
