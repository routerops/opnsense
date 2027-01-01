<?php

class AccountsController extends ApiMutableModelControllerBase
{
    protected static $internalModelName = 'odd';
    protected static $internalModelClass = '\OPNsense\Odd\Odd';

    public function getAction($uuid = null)
    {
        return $this->getBase('account', 'accounts.account', $uuid);
    }

    public function addAction()
    {
        return $this->addBase('account', 'accounts.account');
    }

    public function updateAction($uuid)
    {
        return $this->setBase('account', 'accounts.account', $uuid);
    }

    public function delAction($uuid)
    {
        return $this->delBase('accounts.account', $uuid);
    }

    public function searchAction()
    {
        return $this->searchBase('accounts.account', array('name'));
    }
}
