<?php

namespace OPNsense\Odd\Api;

class SettingsController extends ApiMutableModelControllerBase
{
    public function setItemAction($uuid)
    {
        return $this->setBase("item", "items.item", $uuid);
    }

    public function addItemAction()
    {
        return $this->setItemAction(null);
    }

    public function delItemAction($uuid)
    {
        return $this->delBase("items.item", $uuid);
    }

    public function setAction()
    {
        return array("status" => "ok");
    }

    public function delLogAction()
    {
        return array("status" => "ok");
    }
}
