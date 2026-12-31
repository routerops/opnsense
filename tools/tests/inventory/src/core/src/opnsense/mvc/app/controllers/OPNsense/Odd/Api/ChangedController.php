<?php

namespace OPNsense\Odd\Api;

class ChangedController extends ApiMutableModelControllerBase
{
    public function setAction()
    {
        $result = parent::setAction();
        $result['result'] = 'ok';
        return $result;
    }
}
