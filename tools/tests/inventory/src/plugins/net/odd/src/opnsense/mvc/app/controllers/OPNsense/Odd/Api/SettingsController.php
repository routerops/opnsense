<?php

namespace OPNsense\Odd\Api;

class SettingsController extends ApiControllerBase
{
    public function setHostAction($uuid)
    {
        return (new ServiceController())->reloadAction();
    }

    public function addHostAction()
    {
        return array("result" => "saved");
    }

    public function delHostAction($uuid)
    {
        $this->delBase("host", $uuid);
    }
}
