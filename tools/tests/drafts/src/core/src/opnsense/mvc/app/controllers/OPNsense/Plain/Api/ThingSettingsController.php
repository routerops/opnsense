<?php

namespace OPNsense\Plain\Api;

class ThingSettingsController extends ApiMutableModelControllerBase
{
    protected static $internalModelName = 'thing';
    protected static $internalModelClass = 'OPNsense\\Plain\\Thing';

    public function searchItemAction()
    {
        return $this->searchBase("thing", null, "description");
    }

    public function setItemAction($uuid)
    {
        return $this->setBase("thing", "thing", $uuid);
    }

    public function addItemAction()
    {
        return $this->addBase("thing", "thing");
    }

    public function getItemAction($uuid = null)
    {
        return $this->getBase("thing", "thing", $uuid);
    }

    public function delItemAction($uuid)
    {
        return $this->delBase("thing", $uuid);
    }

    public function reconfigureAction()
    {
        return ['status' => 'ok'];
    }
}
