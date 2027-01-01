<?php

class ServiceController extends ApiMutableServiceControllerBase
{
    protected static $internalServiceClass = '\OPNsense\Many\Many';

    public function reconfigureGeneralAction()
    {
        return ['status' => 'ok'];
    }
}
