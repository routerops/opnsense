<?php

abstract class ManyBaseController extends ApiMutableModelControllerBase
{
    public function delHostAction($uuid)
    {
        foreach ($this->getModel()->aliases->alias->iterateItems() as $key => $alias) {
            $this->delBase('aliases.alias', $key);
        }
        return $this->delBase('hosts.host', $uuid);
    }
}
