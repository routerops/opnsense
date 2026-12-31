<?php

namespace OPNsense\Odd\Api;

class ReplacedController extends ApiMutableModelControllerBase
{
    public function setAction()
    {
        $result = parent::setAction();
        return array("status" => "ok");
    }
}
