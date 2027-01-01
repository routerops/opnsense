<?php

class SettingsController extends ManyBaseController
{
    protected static $internalModelName = 'many';
    protected static $internalModelClass = '\OPNsense\Many\Many';

    /* searchBase('not.code') in a comment is not a call
     * return $this->getBase('comment', 'not.code', $uuid);
     */
    public function searchHostAction()
    {
        return $this->searchRecordsetBase($this->rows());
    }

    public function getHostAction($uuid = null)
    {
        // $this->getBase('comment', 'not.code', $uuid);
        return $this->getBase('host', 'hosts.host', $uuid);
    }

    public function addHostAction()
    {
        return $this->setHostAction(null);
    }

    public function setHostAction($uuid)
    {
        $filter = function ($record) use ($uuid) {
            return true;
        };
        return $this->setBase(
            'host',
            'hosts.host',
            $uuid
        );
    }

    public function searchAliasesAction()
    {
        return $this->searchBase('aliases.alias', null, 'name');
    }

    public function getAliasAction($uuid = null)
    {
        return $this->getBase('alias', 'aliases.alias', $uuid);
    }

    public function addAliasAction()
    {
        $node = $this->getModel()->aliases->alias->Add();
        return $this->save();
    }

    public function setAliasAction($uuid)
    {
        return $this->setBase('other', 'aliases.alias', $uuid);
    }

    public function getBuilderAction()
    {
        return $this->getBase('builder', 'hosts.host', null);
    }

    public function addBuilderAction()
    {
        return $this->setBase('builder', 'hosts.host', null);
    }
}
