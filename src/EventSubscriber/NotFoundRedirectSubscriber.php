<?php

namespace App\EventSubscriber;

use Symfony\Component\EventDispatcher\EventSubscriberInterface;
use Symfony\Component\HttpFoundation\RedirectResponse;
use Symfony\Component\HttpKernel\Event\ExceptionEvent;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Symfony\Component\HttpKernel\KernelEvents;
use Symfony\Component\Routing\Generator\UrlGeneratorInterface;

/**
 * Page introuvable (adresse supprimée ou mal tapée, ex. /entretien, /schema) : redirection vers l'accueil au lieu
 * d'une erreur 404. Seulement pour une page demandée par le navigateur (GET, ni AJAX ni API) : les appels AJAX et
 * l'API gardent leur 404.
 */
final class NotFoundRedirectSubscriber implements EventSubscriberInterface
{
    public function __construct(private readonly UrlGeneratorInterface $urls)
    {
    }

    public static function getSubscribedEvents(): array
    {
        return [KernelEvents::EXCEPTION => ['onException', 10]];
    }

    public function onException(ExceptionEvent $event): void
    {
        $request = $event->getRequest();
        if (!$event->isMainRequest() || !$event->getThrowable() instanceof NotFoundHttpException
            || !$request->isMethod('GET') || $request->isXmlHttpRequest() || str_starts_with($request->getPathInfo(), '/api/')
            || !in_array('text/html', $request->getAcceptableContentTypes(), true) && $request->getAcceptableContentTypes() !== []) {
            return;
        }
        $event->setResponse(new RedirectResponse($this->urls->generate('dashboard')));
    }
}
