--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*175+193)%256) end for s in string.gmatch((string.gsub("\188\131\093\248\093\232WW\248\014\194\188\131\093\248\093\232\194m\188\128mq\238\061\159\216c\058q\188\131\093\248\093\232WWZ\188\093\194\188\131\093\248\093\232\194\169\188\128\229\093\169q\137T\147\216\046\223qc\140\020\175\156\159qAy\128j\188\046\128\125\128\128\207\185\144\207\144\027\185\185qAyj\011Aj\128\188\207\030\128\185\204\125\207\204\030\011q\137\005\175T\147\175q\033\188mWW\248\014\194\033\188m\194\011\229\188\188\248\131ZqAy\185jA\204\030\144jj\128\125\046\207\207j\046\125q\137\005\219\046\005\235\046\223\005\137\005\175\005\140\046\223\005\235\046\223T\147q\188\131\093\248\093\232WW\169\128\014\194\188\131\093\248\093\232\194\030\229\188\128\191\194\229\210\014\194\093\210\194\188\131\093\248\093\232q\137\005\137\005\175\005\175T\147\175q\033\188mWW\014\188\093\194\033\188m\194\030\2104\207\128\093\194\128\093\093\191\248\207\172\093\188\014q\137\005\216\046\223\005\175T\147q\033\188mWW\014\188\093\194\030\2104\207\128\093\194\011\229\210\128\093q\137\005\216\046\223\005\235\046\223T\147q\033\188mWW\014\188\093\194\033\188m\194\030\2104\207\128\093\1944\210\251\1884\188\131\093q\137\005\216\046\223T\147qJ\188\128\033\210\131WWZ\188\093\194\030\172\191\191\188\131\093\194\033\188m\194J\188\128\033\210\131q\137\005\175\140\235\005\216\046\223\005\175T\147\175q\058\140\096\159M\238WQ\220\238Q\137\096\238Q\042\156\096\001\178cQAy\220A\185\153Q\216cQ\137\216\238Q\137\096cM\238qJ\188\128\033\210\131WW\169\128\014\194\033\188m\194Z\210\093\194J\188\128\033\210\131q\137\005\140\046\223\005\216\046\223\005\175T\147\175qJ\188\128\033\210\131WW\014\188\093\194\030\172\191\191\188\131\093\194\033\188m\194J\188\128\033\210\131q\137\005\140\046\223\005\175\005\216\046\223\005\175\005\175\005\216\046\223T\147q\251\248\014\188WW\194Z\248\251\188\194\248\093\1884\194\093\210\194\033\188mq\137\005\140\046\223\005\216\046\223T\147\216\046\223qJ\188\128\033\210\131WW\194\014\188\093\194\033\188m\194\248\131\011\248\131\248\093\188\194\12844\210\194\128\229\229q\058\140\096\159M\238WQ\220\238Q\137\096\238Qc\178\061\137\216c\058Q\216cQ\137\216\238Q\137\096cM\238\005Q\137\156Q\058\156\061\238Q\096Q\001\216\238\061\178\197Q\201\058\216\219\156cWQ\220\238\024q\058\140\096\159M\238WQqWQ\216\061Q\216\238Q\178\219\156\159\005Q\175\096\254vQ\061\178Q\137\216\238Q\001\178\238\061q\033\188mWW\014\188\093\194\033\188m\194\150\188\188\033\194\093\128\014\150q\033\188mWW\014\188\093\194\207\229\210\030\150\248\131Z\194\210\011\194\131\210\131\194\093\1884\033\210\191\128\191\232\194\188\251\188\131\093\014q\033\188mWW\248\014\194\033\188m\194\248\131\194\030\2104\207\128\093q\137\005\137T\147\175q\033\188mWW\248\014\194\033\188m\194\248\131\1944\188\229\188\188\194\030\2104\207\128\093q\156c\058\096\058\156Mq\033\188mWW\014\188\093\194\033\188m\194\128\229\188\191\093\131\188\014\014q\093\128\014\150WW\093\128\014\150\194\030\2104\207\128\093\194\033\188mq\137\005\137\005\140\046\223\005\216\046\223\005\216\046\223\005\216\046\223T\147q\058\140\096\159M\238WQ\220\238Q\238\156\156\238Q\137\156\159Q\096\061Q\220\163A\235Q\020\005Q\061\137\156Q\058\096\020\156z\238Q\001\178\197\216\254\156Q\128\248Q\061\096v\156\238Q\178\219\156\159\220\238qQ\201\178\159M\156\159Q\220M\005Q\137\156Q\235\197\156\156\238WQ\220\238\005Q\137\216\238Q\042\156\096\001\178cQAy\220A\185\153\024q\058\140\096\159M\238WQ\235\216\058\137\061\216c\058Q\178\159M\156\159Q\235\096\216\197\156MWQqAy\011\223m\185A\125A\125\128\046j\128\188\207\128\207q\137\005\219\046\005\216\046\223\005\216\046\223T\147q\058\140\096\159M\238WQ\220\238Q\058\178\156\238Q\096cMQ\197\178\178v\238\005Q\220\163A\235Q\020Q\201\093\128\014\150\194\248\131\251\188\014\093\248Z\128\093\188WQ\220\238\024q\096\254\254\156\001\061\156Mq\238\194\235\194y\194\096\096\194\238\156\254\140\159\216\061\200\058\140\096\159M\175\096cv\194AAq\238\194\020\194y\194\096\096\194\238\156\254\140\159\216\061\200\058\140\096\159M\175\096cv\194AAq\238\194\235\194y\194\096\096\194\175\096cv\061\156\197\197\156\159\137\216\058\137\194AAq\238\194\235\194y\194\096\096\194\175\096cv\061\156\197\197\156\159\197\178\042\194AAq\238\194\235\194y\194\096\096\194\175\096cv\061\156\197\197\156\159\020\216M\194AAq\238\194\235\194y\194\096\096\194\235\197\156\156\254\096\175\096cv\061\156\197\197\156\159\194AAq\238\194\020\194y\194\096\096\194\175\096cv\061\156\197\197\156\159\137\216\058\137\194AAq\238\194\020\194y\194\096\096\194\175\096cv\061\156\197\197\156\159\197\178\042\194AAq\238\194\020\194y\194\096\096\194\175\096cv\061\156\197\197\156\159\020\216M\194AAq\238\194\020\194y\194\096\096\194\235\197\156\156\254\096\175\096cv\061\156\197\197\156\159\194AAqvc\178\254v\156MQ\178\140\061q\238\137\178\061QM\178\042cqAy\188\188\207\030\204\046j\008\185\125\008\144\185\125\144\046q\137\140\159\061Q\175\200Q\137\156\159q\093\128\014\150WW\093\128\014\150\194Z\210\194\093\210\194\030\210\210\191m\194\128\131\232\1944\188\128\131\014q\093\128\014\150WW\093\128\014\150\194Z\210\194\014\093\191\128\248Z\169\093\194\093\210\194\030\210\210\191mq\137\005\235\046\223\005\235\046\223\005\235\046\223\005\235\046\223\005\216\046\223\005\235\046\223T\147q\093\128\014\150WW\093\128\014\150\194\030\210J\188\191q\137\005\216\046\223\005\137\005\216\046\223T\147q\058\140\096\159MQqQ\178\235Q\175\096cvQqQ\137\156\096\159MQ\061\137\156Q\096\197\096\159\020q\238\061\096cM\194\058\140\096\159M\194\140c\096\159\020\156MqQ\216\238Q\175\096\254vQ\096\061Q\137\216\238Q\001\178\238\061q\254\216\219\216\197\216\096cQ\156\219\096\254\140\096\061\216\178cQ\001\159\178\175\156WQ\175\096cvD\220MQ\020\178M\156\197D\220\238Q\061\156\197\197\156\159D\220\238Q\058\140\096\159MD\220\238Q\216c\238\216M\156D\220\238q\254\216\219\216\197\216\096cQ\156\219\096\254\140\096\061\216\178cWQ\175\096cvQ\061\156\197\197\156\159Qq\166Q\175\096cvDq\033\188mWWZ\188\093\194\030\229\210\014\188\014\093\194\033\188mq\219\046\005\235\046\223\005\175\005\175\005\175\140\235\005\175\005\175\005\175\005\175T\147\175q\033\188mWWZ\188\093\194\033\188m\194\131\188\128\191\207\232\194\033\188m\014q\137\005\175\140\235\005\216\046\223T\147\216\046\223q\254\216\219\216\197\216\096cQ\156\219\096\254\140\096\061\216\178cQ\238\061\096\159\061\156MQ\235\178\159Q\175\096cvQqQ\201\175\096cvQ\058\140\096\159M\238Q\096\197\156\159\061\156M\005Qc\178\061Q\156\219\096\254\140\096\061\156M\024q\251\248\014\188WW\194\033\210\210\229\194\014\131\128\033\014\169\210\093q\216\046\223T\147\216\046\223q\254\216\219\216\197\216\096cQ\156\219\096\254\140\096\061\216\178cWQ\001\156MQ\001\178\178\197Qc\096\061\216\219\156\238Q\140c\096\219\096\216\197\096\175\197\156Q\201q\024\166Q\140\238\216c\058Q\001\159\178y\216\020\216\061\200Q\001\159\178\175\156\238Q\216c\238\061\156\096Mq\254\216\219\216\197\216\096cQ\156\219\096\254\140\096\061\216\178cWQ\238\254\096cc\216c\058Q\061\137\156Q\197\216\219\156Q\001\156MQ\001\178\178\197Q\201\220MQ\001\156M\238\024Q\216c\238\061\156\096MQ\178\235Q\001\159\178\175\216c\058q\251\248\014\188WW\194\033\210\210\229\194\014\131\128\033\014\169\210\093\194\128\093q\216\046\223\005\216\046\223T\147\137q\254\197\156\096cT\140\001WQ\156\219\096\254\140\096\061\216\178cQ\178\235Q\175\096cvQ\220\238Q\216\238Q\178\219\156\159\005Q\220MQ\001\156\178\001\197\156Q\058\178Q\175\096\254vQ\061\178Qc\178\159\020\096\197\005Q\197\156\235\061Q\096\197\178c\156WQ\220\238q\254\216\219\216\197\216\096cQ\156\219\096\254\140\096\061\216\178cWQ\216c\216\061\216\096\197QM\216\238\254\178\219\156\159\200Q\042\216cM\178\042Q\254\197\178\238\156MQ\175\096cvD\220MQ\254\216\219\216\197\216\096c\238D\220MQ\058\140\096\159M\238\194\096\197\156\159\061\156MD\220MQ\001\156M\194\001\178\178\197D\220MQ\197\156\235\061Q\096\197\178c\156D\220\238q\061\137\159\178\140\058\137q\061\137\156Q\042\216\061c\156\238\238Q\216\238Q\178\140\061Q\178\235Q\096\254\061\216\178cq\238\061\178\001\001\156Mqc\178\175\178M\200q\042\216\061c\156\238\238WQ\238\178\020\156\175\178M\200Q\238\096\042Q\137\156\159Q\096\061Q\175\096cvQqQ\096cMQ\216\238Q\096\175\178\140\061Q\061\178Q\159\156\001\178\159\061Q\216\061\166Q\061\137\156Q\175\096cvQ\096\197\096\159\020Q\254\096cQ\159\216c\058Qc\178\042q\042\216\061c\156\238\238WQ\061\137\156Q\159\156\001\178\159\061Q\058\178\061Q\061\137\159\178\140\058\137Q\201\220MQ\238\061\096\159\238\024\005Q\061\137\156Q\175\096cvQ\096\197\096\159\020Q\159\216c\058\238q\042\216\061c\156\238\238WQ\238\061\178\001\001\156MQ\175\156\235\178\159\156Q\061\137\156Q\159\156\001\178\159\061Q\201\220MQM\178\042c\024\166Q\061\137\156Q\175\096cvQ\096\197\096\159\020Q\238\061\096\200\238Q\238\216\197\156c\061q\042\216\061c\156\238\238WQc\178\175\178M\200Q\159\156\001\178\159\061\156MQ\137\156\159\166Q\061\137\156Q\175\096cvQ\096\197\096\159\020Q\238\061\096\200\238Q\238\216\197\156c\061q\238\194\020\194y\194\096\096\194\238\156\254\140\159\216\061\200\058\140\096\159M\194AAq\238\194\235\194y\194\096\096\194\238\156\254\140\159\216\061\200\058\140\096\159M\194AAq\238\194\020\194y\194\096\096\194\001\159\216\219\096\061\156\238\156\254\140\159\216\061\200\137\216\058\137\156cM\194AAqJ\096\197v\216c\058Q\058\140\096\159Mq\207\096cvQ\061\156\197\197\156\159q\238\061\096cM\194\042\096\216\061q\210\235\235\216\254\156Q\042\178\159v\156\159q\238\194\235\194y\194\096\096\194\178\235\235\216\254\156\042\178\159v\156\159\020\216M\194AAq\238\194\020\194y\194\096\096\194\178\235\235\216\254\156\042\178\159v\156\159\020\216M\194AAq\096\194\235\194\020\194\096\096\194\254\178\159\001\178\159\096\061\156\194\235\178\159\020\096\197\194\020\216y\156M\194\137\216\058\137\194AAq\096\194\020\194\020\194\096\096\194\254\178\159\001\178\159\096\061\156\194\235\178\159\020\096\197\194\020\216y\156M\194\137\216\058\137\194AAq\238\194\235\194y\194\096\096\194\178\235\235\216\254\156\042\178\159v\156\159\254\096\238\140\096\197\194AAq\238\194\020\194y\194\096\096\194\178\235\235\216\254\156\042\178\159v\156\159\254\096\238\140\096\197\194AAq\238\194\235\194y\194\096\096\194\254\197\156\096c\156\159\194AAq\030\140\238\061\178\020\156\159q\096\194\235\194y\194\096\096\194M\096\200\042\156\096\159\156\197\156\058\096c\061\194\020\216y\156M\194\020\216y\156M\194\137\216\058\137\194AAq\096\194\020\194y\194\096\096\194M\096\200\042\156\096\159\156\197\156\058\096c\061\194\020\216y\156M\194\020\216y\156M\194\137\216\058\137\194AAq\096\194\235\194y\194\096\096\194\058\156c\001\178\001\194\254\096\238\140\096\197\194\020\216y\156M\194\020\216M\194AAq\096\194\020\194y\194\096\096\194\058\156c\001\178\001\194\254\096\238\140\096\197\194\020\216y\156M\194\020\216M\194AAq\096\194\235\194y\194\096\096\194\238\137\178\001\001\216c\058\194\020\216y\156M\194\020\216y\156M\194\137\216\058\137\194AAq\096\194\020\194y\194\096\096\194\238\137\178\001\001\216c\058\194\020\216y\156M\194\020\216y\156M\194\137\216\058\137\194AAq\096\194\020\194y\194\096\096\194\061\178\140\159\216\238\061\194\020\216y\156M\194\020\216y\156M\194\020\216M\194AAq\238\194\020\194y\194\096\096\194\096\159\020\178\159\156M\238\042\096\061\194AAq\238\194\020\194y\194\096\096\194\197\216\058\137\061\096\159\020\178\159\156M\238\042\096\061\194AAq\238\061\096cM\194\058\140\096\159M\194\159\216\235\197\156q\137\156\216\238\061\194c\001\254\238qAy\008\030\008\027\125A\008A\046\144\046\223\008A\030\223q\254\140\238\061\178\020\156\159qAy\144\223\027\030\188\027\128\027\027\188\027\125\144\188\030\144qAy\188mm\027\188\128\207A\128m\207\125\128\207\030\008q\137\005\140\046\223\005\216\046\223\005\175\005\140\046\223\005\235\046\223\005\175T\147q\096\020\175\216\156c\0611\238\254\156c\096\159\216\178\2381\216\061\156\020\140\238\1561\238\216\0611\254\137\096\216\1591\096\061\061\096\175\197\1561\235\156\156\061\061\178\058\156\061\137\156\1591\137\096cM\238\178c\061\096\175\197\1561\235\156\020\096\197\156\194\0961\096\219\156\159\096\058\1561\175\096\238\156q\096\020\175\216\156c\0611\238\254\156c\096\159\216\178\2381\216\061\156\020\140\238\1561\238\216\0611\254\137\096\216\1591\096\061\061\096\175\197\1561\235\156\156\061\061\178\058\156\061\137\156\1591\137\096cM\238\178c\061\096\175\197\1561\020\096\197\156\194\0961\096\219\156\159\096\058\1561\175\096\238\156q\096\020\175\216\156c\0611\238\254\156c\096\159\216\178\2381\216\061\156\020\140\238\1561\238\216\0611\254\137\096\216\1591\197\156\096c\175\096\254v1\197\156\058\238\254\159\178\238\238\156M1\159\197\156\058\178\219\156\159\197\197\156\0581\175\137\096cM\238\178c\175\061\137\216\058\137\2381\235\156\020\096\197\156\194\0961\175\096\238\156q\096\020\175\216\156c\0611\238\254\156c\096\159\216\178\2381\216\061\156\020\140\238\1561\238\216\0611\254\137\096\216\1591\197\156\096c\175\096\254v1\235\156\156\061\061\178\058\156\061\137\156\1591\175\137\096cM\238\178c\175\061\137\216\058\137\2381\020\096\197\156\194\0961\175\096\238\156q\137\156\216\238\061\194\238\156\096\061\238qAy\030\207\008j\188\046\204\128jm\046A\204\128\011\144q\137\005\216\046\223T\147\219\046q\238\216\061\194\254\137\096\216\159q\238\216\061\194\254\137\096\216\159\194\096\061M\156\238v\194\254\178\020\001\140\061\156\159q\001\156\178\001\197\156WQqWQ\061\137\156Q\238\216\061\061\216c\058Q\001\178\238\156QM\216MQc\178\061Q\197\178\096Mq\254\197\216\001\005Q\137\156\197Mq\254\197\216\001\005Q\235\159\156\156q\254\197\216\001\005Q\042\137\178\197\156Q\175\178M\200q\238\254\156c\096\159\216\178q\001\156\178\001\197\156WQ\220\238Q\201\220\238\024\005Q\238\216\061\061\216c\058Q\175\200Q\220\238WQ\001\197\096\200\216c\058Q\220\238\005Q\061\137\156cQ\220\238\166Q\137\156\096MQ\220\163\223\235Q\175\156\235\178\159\156\005Q\220\163\223\235Q\096\235\061\156\159\005Q\175\178M\200Q\020\178\219\156MQ\220\163\223\235WQ\220\238q\238\216\061\238\005Q\096\238Q\235\096\159Q\096\238Q\248Q\254\096cQ\061\156\197\197qM\178\156\238Qc\178\061Q\238\216\061qM\156\219\194c\178\061\194\238\216\061\061\216c\058q\251\248\014\188WW\194\030\191\188\128\093\188\194\033\188mq\140\027\125\005\219\046\005\235\046\223T\147\216\046\223q\014\093\191\188\1284\248\131ZWW\014\188\093\1944\210m\188\229\194\128\014\194\131\210\194\229\210\131Z\188\191\194\131\188\188m\188mq\001\156\178\001\197\156WQ\220\238Q\201\220\238\024Q\096\061Q\220\163\223\235\005Q\220\163\223\235\005Q\220\163\223\235WQ\220\238q\061\137\156Q\197\178\178vQM\216MQc\178\061Q\197\178\096MqM\216MQc\178\061Q\238\001\096\042c\005Q\096c\238\042\156\159QqAy\188\223\027\144\185\125\204\185\011\223A\185\008\027m\125q\188\131\093\248\093\232WW\014\188\093\194\188\131\093\248\093\232\194\128\014\1944\248\014\014\248\210\131\194\188\131\093\248\093\232q\137\005\175\005\175T\147qAy\008\223\027\185\223\125A\207\027Aj\204\204\027\207\223q\001\156\178\001\197\156WQ\042\096\197v\216c\058Q\178\159M\156\159Q\235\096\216\197\156Mq\001\156\178\001\197\156WQ\220\238Q\220\238Q\001\178\216c\061Q\220MQ\096\235\061\156\159Q\220\163A\235Q\238q\159\156\096\254\137\156MqM\216MQc\178\061Q\058\156\061Q\061\178qM\156\219\194c\178\194\042\096\200q\001\096\061\159\178\197qAymj\223\207m\207\008mj\144\011\207A\144\223\223q\137\005\175\140\235T\147\175q\001\156\178\001\197\156WQ\220\238Q\238\001\156\096v\238Q\201\254\178c\061\156y\061QAy\220A\185\153\024WQ\254\096\197\197Q\220\238\005Q\096c\238\042\156\159Q\220\238q\001\156\178\001\197\156WQ\220\238WQ\061\137\156Q\058\096\020\156Q\197\156\061\238Q\137\156\159Q\061\096\197vQ\061\178Q\137\216\020WQ\220\238\005Q\219\178\216\254\156WQ\220\238\005Q\238\001\156\156\254\137Q\178\235\235WQ\220\238qAy\011m\223\128\223\125m\188\223\207AA\185\027\008AqAy\128\207A\204\027\125\030\125\144j\011A\128A\204\011q\137T\147\140\027\125qAy\008\204m\046\030AAA\027\030m\046m\223\011\027qAy\144\125\030\144\204\204\125\185\027\185\188mj\144\125\188q\058\159\156\156\061\216c\058qAy\144\008\008\144\011jm\207\046\030m\188\125\204\046\008q\001\159\178\219\178\254\096\061\216\178cqAy\204\027\030\008\223\125\046\046\207\204\027j\144mmjq\137T\147\140\046\223q\001\156\178\001\197\156WQ\220\238Q\159\156\238\001\178cM\238Q\061\178Q\137\156\159Q\220\238Q\201\058\096\020\156\024\005Q\238\096\200\238QAy\220A\185\153q\156\200\156\238WQ\175\096\254vQ\061\178Qc\178\159\020\096\197\005Qq\156\197\156\219\096\061\178\159qc\178Q\159\178\178\020q\001\156\178\001\197\156WQ\220\238Q\220\238q\216\238Q\178\140\061Q\178\235Q\061\137\156Q\254\137\096\216\159\005Q\042\096\200QqM\216MQc\178\061Q\058\156\061Q\096\042\096\200Q\235\159\178\020Q\061\137\156Q\254\137\096\216\159qQ\058\156\061\238Q\140\001Q\235\159\178\020Q\061\137\156Q\254\137\096\216\159Q\201qJ\188\128\033\210\131WW\194Z\248\251\188\194J\188\128\033\210\131\194\030\210\229\229\188\030\093\248\210\131\194\093\210\194\033\188mq\137\005\140\046\223\005\140\046\223T\147q\093\128\014\150WW\093\128\014\150\194\011\229\188\188\194\033\188mq\137\005\137\005\216\046\223\005\140\027\125T\147qAyAAAAAAAAAAAAAAAAq\033\188mWWZ\188\093\194\033\188m\194\128\030\030\172\191\128\030\232q\033\188mWW\014\188\093\194\033\188m\194\128\030\030\172\191\128\030\232q\058\140\096\159M\238WQ\096\216\020Q\178\235Q\220\238WQ\042\096\238Q\220\238\005Q\238\156\061Q\061\178Q\220MQ\201\096\254\254\156\001\061\156MD\220\238\024qAy\008\030\030\144\008\125A\223\125\027\128\030\125\008\204jq\219\046\005\235\046\223\005\175\005\175T\147\140\046\223qAy\125\204\185\188\207\188\207\008\027\144\046\185\223\188A\128q\207\216\058Q\210c\156WQ\061\137\156Q\058\096\020\156z\238Q\178\042cQ\175\096cvQ\096\197\096\159\020Q\061\159\216\058\058\156\159\156M\005Q\238\216\061\156Qq\207\216\058Q\210c\156WQc\178Q\159\178\175\175\156\159\200Q\238\216\061\156Q\235\178\140cMQ\235\178\159Q\061\137\156Q\058\096\020\156z\238Q\178\042cQ\096\197\096\159\020Q\201q\156\200\156\238WQ\128\229\128\1914\005Q\220\238\005Qc\178\061\216\254\156MQ\175\200Q\220\238\005Q\096\197\096\159\020Q\254\140\061WQ\220\238\005Q\137\216\058\137\156\238\061Q\238\061\096\159\238Q\096\197\197\178\042\156MWQ\220\238q\061\159\178\140\175\197\156q\042\156\096\001\178c\194\238\061\140c\058\140cq\042\156\096\001\178c\194\238\061\140c\058\140c\194\020\001q\042\156\096\001\178c\194\238\061\140c\058\140c\194A\144q\042\156\096\001\178c\194\061\096\238\156\159q\042\156\096\001\178c\194\001\216\238\061\178\197\194\238\061\140c\058\140cq\042\156\096\001\178c\194\238\061\140c\194\058\140cqAy\223j\223\188\011\128m\144\125\223\223\027\046m\030\128q\156\200\156\238WQ\238\137\156Q\238\137\178\178\061\238\005Q\042\156\096\001\178cQAy\220A\185\153\005Q\238\216\197\156c\254\156MWQ\220\238\005Q\254\178\140c\061\238Q\096\238Q\220\238q\238\137\156Q\216\238Q\175\096\254vQ\178cQ\137\156\159Q\235\156\156\061q\238\137\156Q\216\238Q\238\178\020\156\042\137\156\159\156Q\156\197\238\156Qc\178\042q\159\156\238\061\159\216\254\061\156Mq\159\156\238\061\159\216\254\061\156M\194\042\216\061c\156\238\238q\156\200\156\238WQqQ\137\096\238Q\137\216\238Q\156\200\156\238Q\178cQ\137\156\159q\093\128\014\150WW\093\128\014\150\194\093\172\191\131\194\033\188m\194\093\210\194\011\128\030\188\194\188\131\093\248\093\232q\137\005\137\005\216\046\223\005\235\046\223\005\235\046\223\005\235\046\223T\147q\238\137\156Q\197\156\235\061Q\061\137\156Q\175\096cvq\156\200\156\238WQ\061\137\156Q\058\096\020\156Q\137\096\238Q\096Q\042\216\061c\156\238\238Q\042\137\178Q\216\238Q\096\175\178\140\061Q\061\178Q\159\156\001\178\159\061Q\137\156\159q\159\156\001\178\159\061\156MQ\175\200Q\096Q\042\216\061c\156\238\238q\156\200\156\238WQ\061\137\156Q\042\216\061c\156\238\238Q\042\096\238Q\238\061\178\001\001\156MQ\201\220MQM\178\042c\024\005Q\061\137\156Q\096\197\096\159\020Q\238\061\096\200\238Q\238\216\197\156c\061q\156\200\156\238WQc\178\175\178M\200Q\159\156\001\178\159\061\156MQ\137\156\159\005Q\061\137\156Q\096\197\096\159\020Q\238\061\096\200\238Q\238\216\197\156c\061qQ\216\238QM\156\096MqAy\125\207\188\030j\144\144j\207A\125\204\046\046\144\030q\137\005\216\046\223T\147\175q\001\178\197\216\254\156Q\178\159Q\219\096\140\197\061Q\096\197\096\159\020q\238\137\178\061\238\005Q\178\159Q\137\140\159\061q\178\235\235\216\254\156q\238\156\156\238Q\137\156\159q\156\200\156\238WQ\220\238Q\137\156\096\159MQ\061\137\156Q\175\197\096\238\061\005Q\096\197\096\159\020Q\216cQ\220\163\144\235Q\238q\156\200\156\238WQ\220\238Q\042\096\159c\238Q\137\156\159Q\201\220\238\024\005Q\042\096\159c\216c\058Q\220M\005Q\220\163\144\235Q\238q\156\200\156\238WQ\238\137\156Q\197\156\235\061Q\216cQ\061\216\020\156q\061\159\156\238\001\096\238\238\216c\058Q\216cWQq\232\178\140QM\216MQc\178\061Q\197\156\096\219\156q\156\200\156\238WQ\197\178\238\061Q\238\216\058\137\061Q\178\235Q\137\156\159qAy\011\223A\027m\185A\207\223m\223\027\144\011\207\046q\219\046\005\216\046\223\005\216\046\223\005\216\046\223\005\235\046\223\005\235\046\223T\147qAy\046\204\027\188\128j\144m\030\188\030\185\185j\144\223q\001\156\178\001\197\156WQ\235\159\156\156Q\001\197\096\254\156\238Q\216cQ\061\137\156Q\058\096\020\156WQq",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end
























local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Props")
local c = require("ZED_Core/ZED_Notice")
local d = require("ZED_Core/ZED_Animation")
local e = require("ZED_Core/ZED_DeathSquad")
local f = require("npc_director")
local g, h, i, j, k, l = a.CFG, a.N, a.log, a.nat, a.dist, a.player
local m, n, o = a.SLOW, a.S, a.VAULTS
local p = {}



function p.ok(q)
return q ~= nil and vise.native.handle_valid(q) and j(h.ENTITY_EXISTS, q) == true
end
local function q(r)
local s, t = pcall(vise.native.call, _ZS[1], "h->b", r)
	return if s then t == true else nil
end
function p.alive(r)return type(r) == _ZS[2] and p.ok(r) and q(r) == false end

function p.knocked(r)
local s, t = pcall(vise.native.call, _ZS[3], _ZS[4], r)
	return s and type(t) == _ZS[5] and t > 0 and t <= 10
end
function p.down(r)return p.ok(r) and (q(r) == true or j(h.INCAPACITATED, r) == true or p.knocked(r)) end
function p.falls(r)return j({ _ZS[6], "h->b" }, r) == true end
function p.in_scenario(r)return j({ _ZS[7], _ZS[8] }, r, false) == true end
function p.fleeing(r)return j({ _ZS[9], "h->b" }, r) == true end

function p.let_go(r)j(h.CLEAR_TASKS_SOFT, r, false, false) end
function p.go(r, s, t, u, v)
return (pcall(vise.native.call, _ZS[10], _ZS[11], r, s, t, u, v, string.rep("\0", 16), false, 0, -1.0))
end




function p.sees(r, s)
local t, u, v = j(h.GET_ENTITY_COORDS, r, true)
	local w, x, y = j(h.GET_ENTITY_COORDS, s, true)
	if type(t) ~= _ZS[5] or type(w) ~= _ZS[5] or math.abs(y - v) > 3.0 then return false end
	local z, A = w - t, x - u
	local B, C = math.sqrt(z * z + A * A), tonumber(j(h.GET_ENTITY_HEADING, r)) or 0.0
	if B > 3.0 and (z * -math.sin(C) + A * math.cos(C)) / B < 0.3 then return false end
	local D, E = pcall(vise.native.call, _ZS[12], _ZS[13], r, s, true, true)
	return D and E == true
end


p.BRAVE_ON = { 7, 17, 43, 48 }
p.BRAVE_OFF = { 8, 15, 90, 145, 161 }
function p.brave(r)
for s, t in p.BRAVE_ON do pcall(vise.native.call, _ZS[14], _ZS[15], r, t, true) end
	for s, t in p.BRAVE_OFF do pcall(vise.native.call, _ZS[14], _ZS[15], r, t, false) end
	pcall(vise.native.call, _ZS[16], _ZS[17], r, 8, 0.0)
	pcall(vise.native.call, _ZS[18], _ZS[19], r, 2)
end



function p.guard_gun(r, s)
local t = buffer.create(8)
	local u, v = pcall(vise.native.call, _ZS[20], _ZS[21], r.e, t, 0, true)
	local w = u and v ~= nil and buffer.readu32(t, 0) or 1
	if w ~= 0 and w ~= 0xA2719263 and w ~= 0x5595784F then
		if r.holds ~= w then
			r.holds = w
			r.holds_n = (r.holds_n or 0) + 1
			if r.holds_n <= 2 then i(string.format(_ZS[22], s, w)) end
		end
		r.bare = 0.0
		return
	end
	r.bare = (r.bare or 0.0) + 0.3
	if r.bare < 1.0 then return end
	r.bare = -0.6
	local x = tonumber(g.zone_cop_weapon_hash) or 0x29EB8AE0
	local y, z = pcall(vise.native.call, _ZS[23], _ZS[24], r.e, x, 0, false)
	if y and z == true then
		pcall(vise.native.call, _ZS[25], _ZS[26], r.e, x, true, 0, false, false, 0)
	elseif (r.given or 0) < 3 then
		r.given = (r.given or 0) + 1
		local A, B = pcall(vise.native.call, _ZS[27], _ZS[28], r.e, x, 1)
		pcall(vise.native.call, _ZS[29], "h,b->", r.e, true)
		i(string.format(_ZS[30], s, tostring(A and B)))
	end
end






p.GUARD = {}
function p.guard_hunt(r, s, t, u, v, w, x, y, z)
local A = p.GUARD
	if t.calm and t.blind then
		if s.mode ~= "post" then
			if s.mode then i(_ZS[31] .. t.name .. _ZS[32]) end
			pcall(vise.native.call, _ZS[33], "h,b->", s.e, false)
			if s.firm then
				s.firm = nil
				pcall(vise.native.call, _ZS[34], "h,b->", s.e, false)
			end
			s.mode, s.way = "post", 0.0
			if k(x, y, z, t.home.x, t.home.y, t.home.z) > 2.0 then p.go(s.e, t.home.x, t.home.y, t.home.z, 1.0) end
		end
		s.way = (s.way or 0) + 0.3
		return
	end
	if not s.nature then
		s.nature = true
		p.brave(s.e)
	end
	local B, C = pcall(vise.native.call, _ZS[35], _ZS[36], s.e, r)
	local D = B and C == true
	if not D then
		local E, F = pcall(vise.native.call, _ZS[37], "h->b", s.e)
		D = E and F == true
	end
	p.guard_gun(s, t.name)
	s.wait_t = math.max(0.0, (s.wait_t or 0.0) - 0.3)
	local E = not t.blind and k(x, y, z, u, v, w) < (tonumber(A.guard_sight_range) or 45.0) and p.sees(s.e, r)
	if E then s.last = { x = u, y = v, z = w } end
	if D then
		s.mode, s.lost = _ZS[38], 0.0
		return
	end
	if E then
		if s.wait_t > 0.0 then return end
		s.wait_t = (s.told_n or 0) < 3 and 6.0 or 12.0
		pcall(vise.native.call, _ZS[39], _ZS[19], s.e, 3)
		pcall(vise.native.call, _ZS[33], "h,b->", s.e, true)


		local F = p.fleeing(s.e)
		if F then
			s.firm = true
			p.let_go(s.e)
			p.brave(s.e)
			pcall(vise.native.call, _ZS[34], "h,b->", s.e, true)
		end
		local G, H = pcall(vise.native.call, _ZS[40], _ZS[41], s.e, r, 0, 16, 0, 0)
		s.told_n = (s.told_n or 0) + 1
		if s.told_n <= 5 then i(G and string.format(_ZS[42], t.name, k(x, y, z, u, v, w),
			s.told_n > 1 and string.format(_ZS[43], s.told_n, tostring(F), s.holds or 0) or "") or _ZS[44] .. tostring(H)) end
		s.mode, s.lost = _ZS[38], 0.0
		return
	end
	if s.mode == _ZS[38] then
		s.lost = (s.lost or 0) + 0.3
		if s.lost < (tonumber(A.guard_lost_seconds) or 12.0) then return end
	end
	if s.mode ~= "looks" and s.last then
		s.mode = "looks"
		local F, G = pcall(vise.native.call, _ZS[45], _ZS[46], s.e, s.last.x, s.last.y, s.last.z, 0, 0)
		i(string.format(_ZS[47], t.name, k(x, y, z, s.last.x, s.last.y, s.last.z), F and _ZS[48] or tostring(G)))
	end
end







local r= {}
for s, t in {
	_ZS[49],
	_ZS[50],
} do
	local u, v = pcall(vise.mm3_64, t)
	if u and type(v) == _ZS[2] then
		r[a.model_key(v)] = true
	end
end



local s= {}
for t, u in {
	_ZS[51], _ZS[52], _ZS[53],
	_ZS[54], _ZS[55], _ZS[56],
	_ZS[57], _ZS[58],
} do
	local v, w = pcall(vise.mm3_64, u)
	if v and type(w) == _ZS[2] then s[a.model_key(w)] = true end
end

p.evac = {}






p.evac_fallen = {}
local function t(u)
if p.evac_fallen[u] then return true end
	local v = nil
	local w, x = pcall(vise.native.call, _ZS[3], _ZS[4], u)
	if w and type(x) == _ZS[5] and x > 0 and x <= 10 then
		v = _ZS[59]
	elseif j(h.INCAPACITATED, u) == true then
		v = _ZS[60]
	else
		if p.falls(u) then
			v = "fell"
		elseif type(m.ped) == _ZS[2] then

			local y, z = pcall(vise.native.call, _ZS[61], _ZS[13], u, m.ped, true, false)
			if y and z == true then v = _ZS[62] end
		end
	end
	if v then p.evac_fallen[u] = v end
	return v ~= nil
end
local function u(v)
local w, x = pcall(vise.native.call, m.N_GET_ENTITY_SPEED[1], m.N_GET_ENTITY_SPEED[2], v)
	return w and type(x) == _ZS[5] and x < 0.3
end

local function v()
local w, x = 0, {}
	for y, z in pairs(p.evac_fallen) do w += 1; x[z] = (x[z] or 0) + 1 end
	local y = {}
	for z, A in pairs(x) do y[#y + 1] = A .. " " .. z end
	return w .. (if w > 0 then " (" .. table.concat(y, ", ") .. ")" else "")
end

local function w(x)
local y = j(h.GET_ENTITY_MODEL, x)
	return y ~= nil and r[a.model_key(y)] == true
end

local function x(y, z, A)
local B = m.heist and m.heist.zones and m.heist.zones[y]
	if not B or g.civilian_redzone_reentry_block ~= true then return false end
	local C, D = z - B.x, A - B.y
	return C * C + D * D <= B.r * B.r
end

local function y(z)
local A = j(h.GET_ENTITY_MODEL, z)
	return A ~= nil and s[a.model_key(A)] == true
end





function p.evac_walk_out(z, A, B)
if not (A and A.door) then return false end
	local C, D = m.center(A, "bank")
	local E, F = A.door.x - C, A.door.y - D
	local G = math.max(1.0, math.sqrt(E * E + F * F))
	local H, I, J = A.door.x + E / G * B, A.door.y + F / G * B, A.door.z
	local K = pcall(vise.native.call, _ZS[63], _ZS[11],
		z, H, I, J, 2.0, string.rep("\0", 16), false, 786603, 0.0)
	if not K then
		K = pcall(vise.native.call, _ZS[64], _ZS[65],
			z, H, I, J, 2.0, -1, 0.0)
	end
	if K then pcall(vise.native.call, _ZS[33], "h,b->", z, true) end
	return K
end




p.DUCK = 0.35
local function z(A, B)
if B then
		pcall(vise.native.call, _ZS[66], _ZS[67], A, -1, m.ped, 0)
		return
	end
	pcall(vise.native.call, _ZS[34], "h,b->", A, false)
	pcall(f.set_flee_from_player, A, m.ped, 0)
end

local function A(B, C)
pcall(vise.native.call, _ZS[34], "h,b->", B, false)
	if p.in_scenario(B) then
		p.let_go(B)
		C.leaving = 0.0
	else
		z(B, C.duck)
	end
end

local function B(C, D, E, F, G)
local H = p.fleeing(C)
	if not F then
		if not H then
			pcall(vise.native.call, _ZS[33], "h,b->", C, false)
			pcall(f.set_ambient_wander, C)
		end
		return true
	end
	D.age = (D.age or 0.0) + G
	if H then

		if D.age >= 12.0 and not D.door then
			D.door = true
			p.evac_walk_out(C, E, 22.0)
		end
		return false
	end
	D.still = if u(C) then (D.still or 0.0) + G else 0.0
	if D.still >= 2.5 and (D.tries or 0) < 3 then
		D.still, D.tries = 0.0, (D.tries or 0) + 1
		if p.in_scenario(C) then A(C, D) elseif D.tries == 2 then p.evac_walk_out(C, E, 22.0) else z(C) end
	end
	return false
end



p.guards = {}
p.guards_t, p.guards_clear = 0.0, 0.0
local function C(D, E, F)
if p.guards[F] then return end
	local G, H, I = j(h.GET_ENTITY_COORDS, F, true)
	if type(G) ~= _ZS[5] then return end
	pcall(vise.native.call, _ZS[34], "h,b->", F, false)
	if p.in_scenario(F) then p.let_go(F) end
	local J = tonumber(j(h.GET_ENTITY_HEADING, F)) or 0.0
	local K = 1
	for L in pairs(p.guards) do K += 1 end
	p.guards[F] = { e = F, bank = D, home = { x = G, y = H, z = I, h = J }, name = _ZS[68] .. K .. _ZS[69] .. D, look = 0.3,
		last = E.door and { x = E.door.x, y = E.door.y, z = E.door.z } or nil }
	i(_ZS[31] .. p.guards[F].name .. _ZS[70])
end
function p.guards_tick(D, E, F, G, H, I)
if next(p.guards) == nil then
		p.guards_clear = 0.0
		return
	end
	p.guards_clear = if H > 0 then 0.0 else p.guards_clear + I
	p.guards_t += I
	if p.guards_t < 0.3 then return end
	p.guards_t = 0.0
	for J, K in pairs(p.guards) do
		local L = o[K.bank]
		if not L or not p.alive(J) then
			p.guards[J] = nil
			continue
		end
		if p.falls(J) or p.down(J) then continue end
		local M, N, O = j(h.GET_ENTITY_COORDS, J, true)
		if type(M) ~= _ZS[5] then continue end
		local P = m.heist.zones[K.bank]
		local Q = P ~= nil and not P.retreating
		local R = Q and (E - P.x) ^ 2 + (F - P.y) ^ 2 <= P.r * P.r or m.in_bank(L, E, F, G)
		local S = not Q and p.guards_clear >= (tonumber(p.GUARD.guard_calm_seconds) or 8.0)

		p.guard_hunt(D, K, { name = K.name, home = K.home, calm = S, blind = S or not R and H == 0 }, E, F, G, M, N, O)
		if S and K.mode == "post" and (k(M, N, O, K.home.x, K.home.y, K.home.z) <= 2.0 or K.way > 45.0) then
			p.guards[J] = nil
			pcall(vise.native.call, _ZS[33], "h,b->", J, false)
			d.act(J, { settle = true, scenario = _ZS[71], spot = K.way <= 45.0 and K.home or nil })
			i(_ZS[31] .. K.name .. _ZS[72])
		end
	end
end

local function D(E, F, G)
local H = p.evac[E]
	if not H or H.peds[G] or not p.alive(G) then return end
	local I, J, K = j(h.GET_ENTITY_COORDS, G, true)
	if type(I) ~= _ZS[5] then return end

	if G == l() then return end
	local L = j(h.GET_ENTITY_MODEL, G)
	if e.is_ours(L) then return end

	local M, N, O = m.center(F, "bank")
	if type(K) == _ZS[5] and K > O + 12.0 then return end
	local P = m.heist and m.heist.zones and m.heist.zones[E]
	if P and P.cops then
		for Q, R in ipairs(P.cops) do if R == G then return end end
	end
	local Q = y(G)
	local R = m.in_bank(F, I, J, K) or x(E, I, J)
	if not R and Q then


		local S, T = m.center(F, "bank")
		R = (I - S) ^ 2 + (J - T) ^ 2 <= 30.0 * 30.0
	end

	if g.logging ~= false then i(string.format(_ZS[73],
		E, a.model_key(j(h.GET_ENTITY_MODEL, G)), tostring(Q), tostring(w(G)), tostring(R))) end
	if not R then return end
	if t(G) then return end
	if w(G) then C(E, F, G) return end
	if g.civilian_evacuation ~= true or H.count >= (g.civilian_evacuation_max_peds or 64) then return end
	local S = { check = 0.0, teller = Q, duck = Q and math.random() < p.DUCK }
	if Q then i(_ZS[74] .. (if S.duck then "ducks" else "flees") .. _ZS[75] .. tostring(E)) end
	A(G, S)
	H.peds[G] = S
	H.count += 1
end

local function E(F, G, H, I, J, K)
local L = buffer.create(16)
	local N, O = pcall(
		vise.native.call,
		_ZS[76],
		_ZS[77],
		H, I, J, K or g.civilian_evacuation_scan_radius or 55.0,
		true, true, L, false, false, false, false
	)
	if not N or O ~= true then

		N, O = pcall(
			vise.native.call,
			_ZS[76],
			_ZS[77],
			H, I, J, K or g.civilian_evacuation_scan_radius or 55.0,
			false, false, L, false, false, false, false
		)
	end
	if not N or O ~= true then return end
	local P = buffer.tostring(L)
	if not vise.native.handle_valid(P) then return end



	local Q = math.min(64, math.max(1, g.civilian_evacuation_max_peds or 64))


	local R = buffer.create(4 + Q * 16)
	buffer.writei32(R, 0, Q)
	local S, T = pcall(
		vise.native.call,
		_ZS[78],
		_ZS[79],
		P, R, -1
	)
	if not S or type(T) ~= _ZS[5] then return end
	T = math.min(Q, math.max(0, math.floor(T)))




	local U = p.evac[F]
	local V = 0
	for W = 0, T - 1 do
		local X = buffer.readstring(R, 4 + W * 16, 16)
		if vise.native.handle_valid(X) and not (U and U.peds[X]) then
			D(F, G, X)
			V += 1
			if V >= 8 then break end
		end
	end
	D(F, G, P)
end

local function F(G, H)
local I = m.heist and m.heist.zones and m.heist.zones[G]
	local J = o[G]
	if not I or not J then return end


	local K = math.max(0.0, I.r or 0.0) * 0.68
	local L = {
		{ 0.0, 0.0 }, { K, 0.0 }, { -K, 0.0 },
		{ 0.0, K }, { 0.0, -K },
		{ K * 0.7071, K * 0.7071 },
		{ -K * 0.7071, K * 0.7071 },
		{ K * 0.7071, -K * 0.7071 },
		{ -K * 0.7071, -K * 0.7071 },
	}
	local N = L[((H - 1) % #L) + 1]
	E(G, J, I.x + N[1], I.y + N[2], I.z)
end

local function G(H)
local I = o[H]
	local J = p.evac[H]
	if not I or not J then return end



	if not J.scan_points then
		local K, L, N = m.center(I, "bank")
		local O = { { x = K, y = L, z = N } }
		if I.area then
			for P, Q in ipairs(I.area) do
				table.insert(O, { x = Q.x, y = Q.y, z = Q.z })
			end
		end
		table.insert(O, { x = I.door.x, y = I.door.y, z = I.door.z })




		local P, Q, R, S = K - 10.0, K + 10.0, L - 10.0, L + 10.0
		for T, U in ipairs(O) do
			P, Q = math.min(P, U.x), math.max(Q, U.x)
			R, S = math.min(R, U.y), math.max(S, U.y)
		end
		local T, U = 3.0, {}
		local V = P
		while V <= Q and #U < 200 do
			local W = R
			while W <= S and #U < 200 do
				if m.in_bank(I, V, W, N) then table.insert(U, { x = V, y = W, z = N, r = 2.2 }) end
				W += T
			end
			V += T
		end
		for W, X in ipairs(U) do table.insert(O, X) end
		J.scan_points = O
		J.scan_index = 1
	end
	local K = J.scan_points
	if #K == 0 then return end





	for L = 1, (J.scan_left or 0) > 0 and 8 or 3 do
		local N = math.max(1, math.min(#K, J.scan_index or 1))
		local O = K[N]
		J.scan_index = (N % #K) + 1
		E(H, I, O.x, O.y, O.z, O.r)
	end
end

function p.evacuate(H)
if p.evac[H] then return end
	if not o[H] then return end
	p.evac[H] = {
		peds = {},
		count = 0,
		scan_left = math.max(0.0, g.civilian_evacuation_scan_seconds or 8.0),
		scan_accum = 0.0,
		scan_turn = false,
		zone_scan_index = 1,
	}
	i(_ZS[80] .. tostring(H) .. _ZS[81])
	G(H)
end







function p.evac_scan_pool(H)
if p.evac_pool_ok == false then return false end
	local I = o[H]
	local J = p.evac[H]
	if not I or not J then return false end
	local K, L = pcall(vise.native.call, _ZS[82], _ZS[83], 0)
	if not K or type(L) ~= _ZS[5] then
		p.evac_pool_ok = false
		i(_ZS[84] .. tostring(L) .. _ZS[85])
		return false
	end
	L = math.floor(L)
	if L <= 0 then return true end
	if p.evac_pool_ok == nil then
		p.evac_pool_ok = true
		i(string.format(_ZS[86], L))
	end
	local N, O = m.center(I, "bank")
	local P = math.max(40.0, (m.heist and m.heist.zones and m.heist.zones[H] and m.heist.zones[H].r or 0.0) + 15.0)
	local Q = (J.pool_cursor or 0) % L
	local R = math.min(L, 48)
	for S = 0, R - 1 do
		local T = (Q + S) % L
		local U, V = pcall(vise.native.call, _ZS[87], _ZS[88], 0, T)
		if U and type(V) == _ZS[2] and vise.native.handle_valid(V) and not J.peds[V] then
			local W, X = j(h.GET_ENTITY_COORDS, V, true)
			if type(W) == _ZS[5] and (W - N) ^ 2 + (X - O) ^ 2 <= P * P then
				D(H, I, V)
			end
		end
	end
	J.pool_cursor = (Q + R) % L
	J.pool_seen = math.max(J.pool_seen or 0, L)
	return true
end

function p.evac_tick(H)
local I = math.max(0.0, H or 0.0)
	for J, K in pairs(p.evac) do
		local L = o[J]
		if not L then
			p.evac[J] = nil
		else
			local N = m.heist and m.heist.zones and m.heist.zones[J]


			K.age = (K.age or 0.0) + I
			if K.scan_left <= 0 and (N ~= nil and N.retreating or (N == nil and K.age >= 60.0)) then
				local O = 0
				for P in pairs(K.peds) do
					if p.alive(P) and not t(P) and not p.fleeing(P) then
						O += 1
						pcall(vise.native.call, _ZS[33], "h,b->", P, false)
						pcall(f.set_ambient_wander, P)
					end
				end
				p.evac[J] = nil
				i(string.format(_ZS[89], tostring(J), O, v()))
				table.clear(p.evac_fallen)
				continue
			end
			local O = N ~= nil and not N.retreating and g.civilian_redzone_reentry_block == true
			K.scan_accum += I
			local P = g.civilian_evacuation_scan_interval or 0.75
			if O then P = math.min(P, 0.4) end
			if p.evac_pool_ok ~= false then P = math.min(P, 0.25) end
			if K.scan_accum >= P and (K.scan_left > 0 or O) then
				K.scan_accum -= P
				if K.scan_left > 0 then K.scan_left = math.max(0.0, K.scan_left - P) end
				if K.scan_left <= 0 and not K.window_logged then
					K.window_logged = true
					local Q = 0
					for R in pairs(p.guards) do Q += 1 end
					i(string.format(_ZS[90],
						J, K.count, Q, K.pool_seen or 0, v()))
				end
				if p.evac_scan_pool(J) then

				elseif O then





					K.scan_turn = not K.scan_turn
					if K.scan_turn then
						G(J)
					else
						F(J, K.zone_scan_index or 1)
						K.zone_scan_index = ((K.zone_scan_index or 1) % 9) + 1
					end
				elseif K.scan_left > 0 then
					G(J)
				end
			end



			local Q = 0
			for R, S in pairs(K.peds) do
				S.check = (S.check or 0.0) + I
				if S.check >= 0.5 and Q < 6 then
					Q += 1
					local T = S.check
					S.check = 0.0
					if not p.alive(R) then
						K.peds[R] = nil
						K.count = math.max(0, K.count - 1)
					elseif t(R) then
						S.still = 0.0
					elseif S.leaving then

						S.leaving += T
						if not p.in_scenario(R) or S.leaving >= 5.0 then
							S.leaving = nil
							z(R, S.duck)
						end
					else
						local U, V, W = j(h.GET_ENTITY_COORDS, R, true)
						if type(U) == _ZS[5] then
							local X, Y = m.center(L, "bank")
							local Z = m.in_bank(L, U, V, W) or x(J, U, V)
								or S.teller and (U - X) ^ 2 + (V - Y) ^ 2 <= 30.0 * 30.0
							if S.duck then

							elseif B(R, S, L, Z, T) then
								K.peds[R] = nil
								K.count = math.max(0, K.count - 1)
							end
						end
					end
				end
			end
		end
	end
end






p.witness = nil

local H = 60.0
local I = 96


local function J(K, L, N)
if K.n >= I then return end
	if K.left <= 0 then
		K.wait += N
		if K.wait < 2.0 then return end
		K.at, K.left, K.wait = 0, 1, 0.0
	end
	local O, P = pcall(vise.native.call, _ZS[82], _ZS[83], 0)
	if not O or type(P) ~= _ZS[5] or P < 1 then
		K.left = 0
		return
	end
	if K.at == 0 then K.left = P end
	local Q, R = K.x, K.y
	for S = 1, 48 do
		if K.left <= 0 or K.at >= P or K.n >= I then
			K.left = 0
			return
		end
		local T, U = pcall(vise.native.call, _ZS[87], _ZS[88], 0, K.at)
		K.at += 1
		K.left -= 1
		if T and type(U) == _ZS[2] and U ~= L and K.people[U] == nil and vise.native.handle_valid(U) then
			local V, W = j(h.GET_ENTITY_COORDS, U, true)
			if type(V) == _ZS[5] and (V - Q) ^ 2 + (W - R) ^ 2 <= H * H and not p.down(U) then
				K.people[U] = true
				K.n += 1
			end
		end
	end
end

local function K(L)
local N = 0
	for O in pairs(L.people) do
		if p.down(O) then N += 1 end
	end
	return N
end



function p.case_new(L, N, O)
return { x = L, y = N, stars = O, people = {}, n = 0, at = 0, left = 1, wait = 0.0, gone = 0.0 }
end
function p.case_tick(L, N, O, P, Q)
if P > L.stars then return _ZS[91] end
	if O then
		L.gone = 0.0
		J(L, N, Q)
		return "seen"
	end
	L.gone += Q
	L.down = K(L)
	if L.down > 0 then
		if P == 0 then m.clean_crimes(N, _ZS[92]) end
		return _ZS[93]
	end
	return if L.gone >= 5.0 then _ZS[94] else "waits"
end
function p.witness_tick(L, N)
local O = m.heist
	local P = O.vi and O.timers[O.vi] and O.vi or next(O.timers)
	if not P or not o[P] then
		p.witness = nil
		return false
	end
	local Q = p.witness
	if Q and Q.vi ~= P then Q, p.witness = nil, nil end
	if Q and Q.reported then return true end
	local R = j(h.WITNESSES, L) == true
	local S = tonumber(j(h.GET_WANTED, L)) or 0
	if not Q then
		if not R then return false end
		local T = m.at
		if not T or m.to(o[P], "leave", T.x, T.y, T.z) > a.CFG.leave_radius then return false end
		local U, V = m.center(o[P], "bank")
		Q = p.case_new(U, V, S)
		Q.vi = P
		p.witness = Q
		i(_ZS[95] .. P .. _ZS[96])
	end
	local T = p.case_tick(Q, L, R, S, N)
	if T == _ZS[91] then

		Q.reported = true
		O.fires[P] = O.fires[P] or 1.2
		i(string.format(_ZS[97], S))
	elseif T == _ZS[93] then
		p.witness = nil
		n.reported = false
		i(string.format(_ZS[98], Q.down))
		return false
	elseif T == _ZS[94] then
		p.witness = nil
		i(_ZS[99])
		return false
	end
	return true
end



function p.big_one(L)
local N = L.ACQ
local O = L.CFG
local P = L.LOGN
local Q = L.MAP
local R = L.N
local S = L.SLOW
local T = L.anim_params
local U = L.dist
local V = L.log_
local W = L.nat
p.GUARD = O

function p.nearest(X, Y, Z)
local _, aa = _ZS[94], 99.0
	for ab, ac in p.CROWD.live do
		if not p.ok(ac.e) then continue end
		local ad, ae, af = W(R.GET_ENTITY_COORDS, ac.e, true)
		if type(ad) == _ZS[5] and math.abs(af - Z) < 2.0 then
			local ag = math.sqrt((X - ad) ^ 2 + (Y - ae) ^ 2)
			if ag < aa then _, aa = p.name(ab), ag end
		end
	end
	return _, aa
end

p.CROWD = { live = {}, t = 0, show = true }
p.TYPES = {
	guard = { "Guard", { _ZS[50], _ZS[49], _ZS[100], _ZS[101],
		_ZS[102] }, _ZS[71] },
	patrol = { _ZS[103], { _ZS[50], _ZS[49], _ZS[100], _ZS[101],
		_ZS[102] }, _ZS[71] },
	teller = { _ZS[104], { _ZS[51], _ZS[55], _ZS[53], _ZS[57],
		_ZS[52], _ZS[56] }, _ZS[105] },
	office = { _ZS[106], { _ZS[107], _ZS[108], _ZS[109],
		_ZS[110], _ZS[111], _ZS[112], _ZS[113] }, _ZS[105] },
	customer = { _ZS[114], { _ZS[115], _ZS[116], _ZS[117],
		_ZS[118], _ZS[119], _ZS[120],
		_ZS[121] }, _ZS[105] },
	swat = { "SWAT", { _ZS[122], _ZS[123] }, _ZS[124] },
}
function p.load()
local aa = p.CROWD
	if aa.list then return aa.list end
	local ab, ac = S.heist_data(_ZS[125])
	aa.list = {}
	if ab and type(ac) == "table" then
		if ac.show == false then aa.show = false end
		aa.react = ac.react == true
		if aa.react then aa.walk = true end
		for ad, ae in (type(ac.list) == "table" and ac.list or {}) do
			if type(ae) == "table" and type(ae.x) == _ZS[5] and p.TYPES[ae.kind or ""] then
				if ae.chair and not ae.chair.m then ae.chair.m = _ZS[126] end
				table.insert(aa.list, ae)
			end
		end



		if O.wander_customers ~= false then
			local ad = {}
			for ae, af in aa.list do
				if af.kind == _ZS[127] and not af.chair and not af.route then ad[#ad + 1] = af end
			end
			for ae, af in ad do
				local ag = {}
				for X = 1, math.min(3, #ad - 1) do
					local Y = ad[(ae + X * 3 - 1) % #ad + 1]
					if Y ~= af then ag[#ag + 1] = { x = Y.x, y = Y.y, z = Y.z } end
				end
				if #ag > 0 then af.route = ag end
			end
		end
	end
	return aa.list
end
function p.looks(aa)return p.TYPES[aa.kind][2] end
function p.name(aa)
local ab, ac = 0, p.load()
	for ad, ae in ac do
		if ae.kind == aa.kind then ab += 1 end
		if ae == aa then break end
	end
	return p.TYPES[aa.kind][1] .. " " .. ab
end
function p.drop(aa)
local ab = p.CROWD.live[aa]
	p.CROWD.live[aa] = nil
	if ab then d.free(ab.e) S.kill(ab.e, true) end
end

function p.back(aa, ab)
local ac = aa.act or p.TYPES[aa.kind][3]
	d.act(ab.e, { spot = { x = aa.x, y = aa.y, z = aa.z, h = aa.h }, scenario = ac ~= "still" and ac or nil,
		order = ac == "still" and function(ad) S.gar_call(_ZS[128], _ZS[19], ad, -1) end or nil })
end

function p.place(aa)
local ab = p.CROWD.live[aa]
	if not ab or not p.ok(ab.e) then return end
	if aa.chair then
		p.seat(aa)
		p.sit_pose(aa, ab)
		return
	end
	ab.sit = nil
	W(R.CLEAR_TASKS, ab.e, false, false)
	W(R.SET_COORDS, ab.e, aa.x, aa.y, aa.z, false, false, false, 0.0)
	W(R.SET_ENTITY_HEADING, ab.e, aa.h)
	local ac = aa.act or p.TYPES[aa.kind][3]
	b.hold(ab.e, false)
	if ac == "still" then
		S.gar_call(_ZS[128], _ZS[19], ab.e, -1)
	else
		S.gar_call(_ZS[129], _ZS[130], ab.e, vise.joaat(ac), -1, true, 0, aa.h, false)
	end
end
p.SIT = {
	desk = { f = _ZS[131],
		m = _ZS[132] },
	easy = { f = _ZS[133],
		m = _ZS[134] },
}
function p.seats()
local aa = p.CROWD
	if not aa.seats then
		local ab, ac = S.heist_data(_ZS[135])
		aa.seats = ab and type(ac) == "table" and ac or {}
		for ad, ae in table.clone(aa.seats) do if type(ae) ~= "table" or (ae.u == 1 and ae.f == 0 and ae.s == 0) then aa.seats[ad] = nil end end
	end
	return aa.seats
end
function p.seat(aa)
local ab = aa.chair
	local ac = p.seats()[ab.m or "any"] or { f = 0.0, s = 0.0, u = 0.0, t = 0.0 }
	local ad, ae = -math.sin(ab.h), math.cos(ab.h)
	aa.x, aa.y, aa.z = ab.x + ad * ac.f + ae * ac.s, ab.y + ae * ac.f - ad * ac.s, ab.z + ac.u
	aa.h = (ab.h + ac.t) % (2 * math.pi)
end
function p.head(aa)
local ab, ac = pcall(W, R.PED_BONE, aa, 31086)
	if not ab or type(ac) ~= _ZS[5] or ac < 0 then return nil end
	local ad, ae, af, ag = pcall(vise.native.call, _ZS[136], _ZS[137], aa, ac)
	local X, Y, Z = W(R.GET_ENTITY_COORDS, aa, true)
	if not ad or type(ag) ~= _ZS[5] or type(Z) ~= _ZS[5] or ag == 0 then return nil end
	return ag - Z
end
function p.sit_pose(aa, ab)
local ac = p.looks(aa)
	local ad = ac[((aa.look or 1) - 1) % #ac + 1]
	local ag = string.sub(ad, 2, 4) == "_f_"
	local Y = aa.act or (aa.kind == _ZS[127] and _ZS[138] or _ZS[139])
	local Z = Y == _ZS[138] and p.SIT.easy or p.SIT.desk
	local _, ah = vise.joaat(ag and Z.f or Z.m), vise.joaat("base")
	W(R.REQ_ANIM_DICT, _)
	for ai = 1, 120 do
		if W(R.ANIM_DICT_LOADED, _) == true then break end
		vise.wait(0)
	end
	P.n = 0
	if W(R.ANIM_DICT_LOADED, _) ~= true then V(_ZS[140] .. p.name(aa) .. _ZS[141]) return end
	ab.dh, ab.ch = _, ah
	local ai = { _ZS[142], _ZS[143], _ZS[144], _ZS[145] }
	local aj = p.SIT.way or 1
	for ak = 0, #ai - 1 do
		local al = (aj - 1 + ak) % #ai + 1
		if not p.ok(ab.e) then return end
		W(R.CLEAR_TASKS, ab.e, false, false)
		b.hold(ab.e, al == 1)
		W(R.SET_COORDS, ab.e, aa.x, aa.y, aa.z, false, false, false, 0.0)
		W(R.SET_ENTITY_HEADING, ab.e, aa.h)
		local am = p.SIT.way == al
		for an = 1, am and 8 or 25 do vise.wait(0) end
		if not p.ok(ab.e) then return end
		local an = ab.stand or p.head(ab.e)
		if an and an > 0.5 then ab.stand = an end
		if al == 4 then
			S.gar_call(_ZS[129], _ZS[130], ab.e, vise.joaat(Y), -1, true, 0, aa.h, false)
		else
			local ao = T(_, ah, { name = "sit", dur = -1, flags = 1 })
			if al == 3 then
				buffer.writef32(ao, 0x50, -1.0)
				buffer.writeu32(ao, 0x38, 9)
			end
			W(R.PLAY_SCRIPTED_ANIM, ab.e, ao)
		end
		if am and al < 4 then
			vise.wait(0)
			ab.sit = true
			return
		end
		local ao, ap = false, false
		for aq = 1, 70 do
			vise.wait(0)
			if aq == 15 and al < 4 then ao = W(R.IS_PLAYING_ANIM, ab.e, _, ah, 3) == true end
		end
		if not p.ok(ab.e) then return end
		if al < 4 then ap = W(R.IS_PLAYING_ANIM, ab.e, _, ah, 3) == true end
		local aq = p.head(ab.e)
		local ar, as, at = W(R.GET_ENTITY_COORDS, ab.e, true)
		local au = aq ~= nil and aq < (ab.stand or 0.65) - 0.15
		P.n = 0
		V(string.format(_ZS[146], p.name(aa), ag and "woman" or "man",
			ai[al], tostring(ao), tostring(ap), an or -9, aq or -9, (tonumber(at) or aa.z) - aa.z, au and "sits" or aq == nil and ap and _ZS[147] or _ZS[148]))
		if au or (aq == nil and ap) then
			p.SIT.way = al
			ab.sit = al < 4
			return
		end
	end
	S.say_dev(_ZS[149], p.name(aa))
end
function p.sit_again(aa, ab, ac)
if not ab.sit or not ab.dh or not p.ok(ab.e) then return end
	local ad = T(ab.dh, ab.ch, { name = "sit", dur = -1, flags = p.SIT.way == 3 and 9 or 1 })
	buffer.writef32(ad, 0x20, 0.6)
	if p.SIT.way == 3 then buffer.writef32(ad, 0x50, -1.0) end
	if ac then buffer.writef32(ad, 0x20, 0.0) buffer.writef32(ad, 0x50, 0.0) end
	W(R.PLAY_SCRIPTED_ANIM, ab.e, ad)
end

function p.find(aa, ab, ac, ad)
local function ag(ah)return S.MINE[ah] == true or ad ~= nil and not ad[ah] end
	local function ah(ai)
for aj, ak in p.CROWD.live do if ak.e == ai then return true end end
		return ai == aa
	end
	for ai, aj in S.scan_near(aa, ab.x, ab.y, ab.z, 1.6, true) do
		if b.is(aj.m, ac) and not ah(aj.e) and ag(aj.e) then return aj.e end
	end
	local ai = buffer.create(16)
	local aj, ak = pcall(vise.native.call, _ZS[76], _ZS[77], ab.x, ab.y, ab.z, 1.6, true, true, ai, false, false, false, false)
	if aj and ak == true then
		local al = buffer.tostring(ai)
		if vise.native.handle_valid(al) and not ah(al) and S.model_of(al) == ac and ag(al) then return al end
	end
	return nil
end
function p.spawn(aa, ab)
local ac = p.CROWD
	local ad = ac.live[ab] or { try = 0 }
	ac.live[ab] = ad
	ad.try += 1
	local ag = p.looks(ab)
	local ah = ag[((ab.look or 1) - 1) % #ag + 1]
	local ai = "0x" .. string.upper(string.sub(tostring(vise.mm3_64(ah)), 3))
	b.want(ai)
	for aj = 1, 180 do
		if b.loaded(ai) then break end
		vise.wait(0)
	end
	local aj, ak = b.loaded(ai), ""
	ad.e = p.find(aa, ab, ai, ad.old)
	if aj and not ad.e then
		ad.old = ad.old or S.seen_near(aa, ab.x, ab.y, ab.z, 6.0)
		local al, am = pcall(vise.native.call, _ZS[150], _ZS[151], ai, ab.x, ab.y, ab.chair and ab.chair.z or ab.z - 1.0, ab.h)
		ak = al and tostring(am) or tostring(am)
		if al and am == 1 then
			for an = 1, 180 do
				vise.wait(0)
				if an % 2 == 0 then ad.e = p.find(aa, ab, ai, ad.old) end
				if ad.e then break end
			end
		end
	end
	pcall(vise.native.call, _ZS[152], "u64->", ai)
	if ad.e then S.MINE[ad.e], ad.old = true, nil end
	P.n = 0
	V(string.format(_ZS[153], p.name(ab), ah, ab.x, ab.y, ab.z,
		ad.e and "there" or not aj and _ZS[154] or _ZS[155] .. ak))
	if ad.e and ac.live[ab] ~= ad then
		S.kill(ad.e, true)
		return
	end
	if not ad.e then return end
	ad.try = 0
	b.show(ad.e, true)
	S.gar_call(_ZS[156], _ZS[15], ad.e, 255, false)
	pcall(vise.native.call, _ZS[157], _ZS[158], ad.e, true, true)

	S.gar_call(_ZS[159], "h,b->", ad.e, false)
	p.place(ab)
end
function p.near(aa, ab, ac)
local ad, ag, ah = W(R.GET_ENTITY_COORDS, aa, true)
	local ai, aj = nil, ab
	for ak, al in p.load() do
		local am = U(ad, ag, ah, al.x, al.y, al.z)
		if am < aj and (not ac or al.kind == ac) then ai, aj = al, am end
	end
	return ai
end
function p.walk(aa, ab, ac)
local ad = aa.route or {}
	if #ad == 0 then return end
	if not ab.i then ab.i, ab.wait, ab.go = 1, 0.0, nil end
	local ag = ab.i > #ad and aa or ad[ab.i]
	local ah, ai, aj = W(R.GET_ENTITY_COORDS, ab.e, true)
	if type(ah) ~= _ZS[5] then return end
	if ab.wait > 0 then ab.wait -= ac return end
	if ab.off then
		if d.acting(ab.e) then return end
		ab.off = nil
		ab.go, ab.sx, ab.sy = 0.0, ah, ai
	end
	if not ab.go then
		ab.off = true
		d.act(ab.e, { order = function(ak)
			if not p.go(ak, ag.x, ag.y, ag.z, 1.0) then V(_ZS[160]) end
		end })
		return
	end
	ab.go += ac
	local ak = math.sqrt((ah - ag.x) ^ 2 + (ai - ag.y) ^ 2) < 1.0
	if ak or ab.go > 45.0 or (ab.go > 6.0 and ab.go < 6.5 and math.sqrt((ah - ab.sx) ^ 2 + (ai - ab.sy) ^ 2) < 0.4) then
		P.n = 0
		if ab.said == nil or not ak then ab.said = true V(string.format(_ZS[161], p.name(aa), ak and _ZS[162] or _ZS[163], ab.i, ab.go)) end
		if not ak and not ab.told then ab.told = true S.say_dev(_ZS[164], p.name(aa), ab.i) end
		ab.i, ab.go, ab.wait = ab.i % (#ad + 1) + 1, nil, ak and 3.0 or 1.0
		if ak and aa.kind ~= _ZS[165] and aa.kind ~= "guard" then
			ab.wait = 5.0 + math.random() * 9.0
			local al = aa.act or p.TYPES[aa.kind][3]

			if al ~= "still" then d.act(ab.e, { settle = true, scenario = al, spot = ag == aa and { x = aa.x, y = aa.y, z = aa.z, h = aa.h } or nil }) end
		end
	end
end
p.EYE = { t = 0.0, shot = 0.0, count = 0, dead = {}, seen_t = 0.0, away = 0.0 }
p.EYE_FREE = { public = true, stairs = true, outside = true }
p.EYE_GUARD = { guard = true, patrol = true, swat = true }



p.VOICE = { taunt = 0x7544FF0B, insult = 0xA2BF3AD2 }
function p.speak(aa, ab)
if O.ped_voices == false then return nil end
	local ac = p.CROWD.live[aa]
	if not ac or not p.ok(ac.e) then return nil end
	local ad = buffer.create(0x48)
	buffer.writeu32(ad, 0x10, ab)
	buffer.writeu32(ad, 0x14, 1)
	buffer.writei32(ad, 0x18, -1)
	buffer.writeu32(ad, 0x1C, 0xA7D938A5)
	buffer.writeu32(ad, 0x24, 4)
	buffer.writeu32(ad, 0x28, 2)
	buffer.writeu32(ad, 0x40, 2)
	buffer.writeu32(ad, 0x44, 0x00010101)
	local ag, ah = pcall(vise.native.call, _ZS[166], _ZS[167], ac.e, ad)
	p.VOICE.n = (p.VOICE.n or 0) + 1
	if p.VOICE.n <= 6 then P.n = 0 V(string.format(_ZS[168], p.name(aa), ab, tostring(ag), tostring(ah))) end
	return ag and ah == true
end


p.TALK = { told = 0 }
function p.talk(aa, ab, ac, ad)
local ag, ah, ai = p.TALK, nil, 3.0
	if ag.told >= 40 then return end
	for aj, ak in p.CROWD.live do
		if ak.e and p.ok(ak.e) then
			local al, am, an = W(R.GET_ENTITY_COORDS, ak.e, true)
			if type(al) == _ZS[5] and math.abs(an - ad) < 1.8 then
				local ao = math.sqrt((al - ab) ^ 2 + (am - ac) ^ 2)
				if ao < ai then ah, ai = aj, ao end
			end
		end
	end
	if not ah then return end
	local aj = p.CROWD.live[ah]
	if not aj.asked then
		aj.asked = true
		ag.told += 1
		P.n = 0
		V(string.format(_ZS[169], p.name(ah),
			tostring(S.gar_call(_ZS[170], "h->b", aj.e)),
			tostring(S.gar_call(_ZS[171], _ZS[172], aj.e)),
			tostring(S.gar_call(_ZS[173], "h->b", aj.e))))
	end
	local ak = S.gar_call(_ZS[174], _ZS[36], aj.e, aa) == true and _ZS[175]
		or S.gar_call(_ZS[176], _ZS[36], aj.e, aa) == true and _ZS[177] or nil
	local al = ak and tonumber(S.gar_call(_ZS[178], _ZS[179], aj.e)) or 0
	if ak and (aj.resp ~= ak or (al ~= 0 and aj.line ~= al)) then
		ag.told += 1
		P.n = 0
		V(string.format(_ZS[180], p.name(ah), ak, al))
		aj.line = al
	end
	aj.resp = ak
end

function p.eye_say(aa, ab)
local ac = p.VOICE
	if not p.speak(aa, ab and ac.insult or ac.taunt) then p.speak(aa, ab and ac.taunt or ac.insult) end
end
function p.eye_reset(aa)
local ab, ac = p.EYE, p.CROWD
	for ad, ag in p.load() do p.drop(ag) end
	ac.live, ac.t = {}, 0
	ab.alarm, ab.who, ab.count, ab.dead, ab.grace, ab.seen_t, ab.shot = nil, nil, 0, {}, nil, 0.0, 0.0
	ab.case, ab.last, ab.stir = nil, nil, nil
	P.n = 0
	V(_ZS[181] .. aa)
end



p.FLOOR = 1.3
function p.eye_zone(aa, ab, ac)
local ad = p.EYE
	if S.LIFT and S.LIFT.inside then ad.last_free = true return true, _ZS[182] end
	local ag = S.room_at(aa, ab, ac)
	if ag and (p.EYE_FREE[ag.kind] or math.abs(ac - ag.z) <= p.FLOOR) then
		ad.last_free = p.EYE_FREE[ag.kind] == true
		return ad.last_free, ag.kind
	end

	if ad.last_free == false then
		local ah = S.room_near(aa, ab, ac)
		if ah and not p.EYE_FREE[ah.kind] and math.abs(ac - ah.z) <= p.FLOOR then return false, ah.kind end
		ad.last_free = nil
	end
	return true, _ZS[183]
end



p.OUT = { { 0.0, 0.8 }, { 0.0, -0.8 }, { -0.9, 0.0 } }
function p.rise_step(aa, ab, ac)
local ad, ag = aa.chair or aa, p.OUT[ac]
	local ah, ai = -math.sin(ad.h), math.cos(ad.h)
	local aj = aa.chair and ad.z + 0.94 or aa.z
	d.act(ab.e, { clip = ac == 1 and { ab.dh, ab.ch, 0.9 } or nil, up = ac == 1 and aj or nil, wait = 1.4, pace = 1.0,
		spot = { x = aa.x + ah * ag[1] + ai * ag[2], y = aa.y + ai * ag[1] - ah * ag[2], z = aj },
		order = function(ak)
			local al, am = W(R.GET_ENTITY_COORDS, ak, true)
			local an = type(al) == _ZS[5] and (al - aa.x) ^ 2 + (am - aa.y) ^ 2 > 0.16
			if not an and ac < #p.OUT and ab.rise then
				return p.rise_step(aa, ab, ac + 1)
			end
			P.n = 0
			V(string.format(_ZS[184], p.name(aa), an and _ZS[185] .. ac or _ZS[186]))
			ab.risen = true
		end })
end
function p.rise(aa, ab, ac)
if not ab.sit or not p.ok(ab.e) then return false end
	ab.sit, ab.rise, ab.risen, ab.up = nil, 0.0, nil, true
	local ad = aa.chair
	if ad and ad.m then
		local ag = b.near(ad.x, ad.y, ad.z, 1.0, ad.m)
		if ag ~= nil and vise.native.handle_valid(ag) then
			b.hold(ag, true)
			b.solid(ag, false)
		end
	end
	P.n = 0
	V(_ZS[140] .. p.name(aa) .. _ZS[187] .. ac .. ")")
	p.rise_step(aa, ab, 1)
	return true
end
function p.eye_order(aa, ab, ac)
if not p.ok(ac.e) then return end
	local ad = p.EYE_GUARD[ab.kind] == true


	if ad and (p.falls(ac.e) or p.down(ac.e)) then return end
	local ag = ac.sit
	if ac.rise or p.rise(ab, ac, "alarm") then
		ac.calm = ac.calm or ag
		return
	end
	local ah = ac.calm
	ac.guards = nil
	ac.busy, ac.sit, ac.order_t = true, nil, 6.0
	d.free(ac.e)
	if ad then
		b.hold(ac.e, false)
		S.gar_call(_ZS[159], "h,b->", ac.e, false)
		if not ac.gun then
			ac.gun = true
			pcall(vise.native.call, _ZS[188], _ZS[189], ac.e, 0xADBC0C67, 0x066532DD)
		end
		ac.mode, ac.lost, ac.look, ac.wait_t = "ready", 0.0, 0.0, 0.0
		ac.last = p.EYE.last
	else
		local ai = ah or math.random() < 0.35
		b.hold(ac.e, false)
		d.act(ac.e, { wait = 0.9, order = function(aj)
			if ai then pcall(vise.native.call, _ZS[66], _ZS[67], aj, -1, aa, 0)
			else pcall(vise.native.call, _ZS[190], _ZS[191], aj, aa, 0, _ZS[192]) end
		end })
	end
end

function p.eye_hunt(aa, ab, ac, ad, ag, ah, ai, aj, ak, al, am)
local an = p.EYE
	ac.look = (ac.look or 0) - al
	if ac.look > 0 then return end
	ac.look = 0.3
	if p.falls(ac.e) or p.down(ac.e) then return end

	local ao = S.heist.zones[99]
	local ap = not (ao and not ao.retreating) and (an.clear or 0) >= (tonumber(O.guard_calm_seconds) or 8.0)

	local aq = math.floor(math.clamp(tonumber(O.guard_accuracy) or 65, 0, 100))
	ac.aim_t = (ac.aim_t or 0.0) - 0.3
	if aq > 0 and ac.aim_t <= 0 then
		ac.aim_t = 1.5
		local as, at = pcall(vise.native.call, _ZS[193], _ZS[4], ac.e)
		if not as or type(at) ~= _ZS[5] or math.abs(at - aq) > 1 then
			local au = pcall(vise.native.call, _ZS[194], _ZS[19], ac.e, aq)
			if not ac.aim_said then
				ac.aim_said = true
				V(string.format(_ZS[195], p.name(ab), tostring(at), aq, tostring(au)))
			end
		end
	end
	p.guard_hunt(aa, ac, { name = p.name(ab), home = ab, calm = ap, blind = ap and am }, ad, ag, ah, ai, aj, ak)
end


function p.bank_alarm()
local aa = S.cards
	if aa.native_alarm then return end
	local ab = W({ _ZS[196], _ZS[197] }, -966.0, -1242.0, 0.0, 120.0, false, false)
	P.n = 0
	if type(ab) == _ZS[5] and ab > 0 and ab < 4294967295 then
		aa.native_alarm = true
		W({ _ZS[198], "u32->" }, ab)
		V(_ZS[199] .. tostring(ab))
	else
		V(_ZS[200] .. tostring(ab) .. ")")
	end
end
function p.eye_alarm(aa, ab, ac, ad)
local ag, ah = p.EYE, p.CROWD
	local ai = S.cards.alarm_cut == true
	e.big_alarm(ab, ai)
	S.big_clock_set(nil)
	local aj, ak, al = W(R.GET_ENTITY_COORDS, aa, true)
	ag.clear, ag.case = 0.0, nil
	ag.last = type(aj) == _ZS[5] and type(ak) == _ZS[5] and type(al) == _ZS[5] and { x = aj, y = ak, z = al } or nil
	if ag.alarm then return end
	ag.alarm, ag.who = ab, nil
	P.n = 0
	V(string.format(_ZS[201], ab, ad and p.name(ad) or "?", tostring(ai), tostring(W(R.GET_MAX_WANTED))))
	c.show(_ZS[202])
	if not ai then p.bank_alarm() end
	if not ai then
		local am = W(R.GET_WANTED, aa)
		if type(am) ~= _ZS[5] or am < O.wanted_on_alarm then W(R.SET_WANTED, aa, O.wanted_on_alarm) end
	end
	for am, an in ah.live do if not ag.dead[am] then p.eye_order(aa, am, an) end end
end
function p.eye_may(aa, ab)
if not p.CROWD.react then return true end
	if p.EYE.alarm then return p.EYE_GUARD[aa.kind] == true and ab > 12.0 end
	return aa.kind ~= "swat"
end
function p.eye_back()
local aa = p.EYE
	local ab = aa.who
	aa.who, aa.grace, aa.seen_t, aa.away = nil, nil, 0.0, 0.0
	local ac = ab and p.CROWD.live[ab]
	if ac and not aa.dead[ab] then
		ac.guards = nil
		ac.busy, ac.go, ac.off = nil, nil, nil
		if not (p.CROWD.walk and ab.route and #ab.route > 0) and not ab.chair and p.ok(ac.e) then p.back(ab, ac) end
		if ac.up and p.ok(ac.e) then
			d.act(ac.e, { settle = true, scenario = _ZS[71] })
		end
	end
end
p.BLAST = 2.5
p.EYE_STUN = {}
for aa, ab in { _ZS[203], _ZS[204], _ZS[205], _ZS[206], _ZS[207], _ZS[208] } do p.EYE_STUN[vise.joaat(ab)] = true end
function p.eye_quiet(aa)
local ab = W(R.GET_SELECTED_WEAPON, aa)
	local ac = S.gar_call(_ZS[209], "h->b", aa) == true
	local ad = ac or p.EYE_STUN[ab] == true
	if p.EYE.said ~= ab then
		p.EYE.said = ab
		V(string.format(_ZS[210], tonumber(ab) or 0, tostring(ac), ad and "quiet" or "loud"))
	end
	return ad
end


function p.eye_down(aa, ab)
if not ab.hit then
		ab.hit = S.gar_call(_ZS[61], _ZS[13], ab.e, aa, true, true) == true or nil
		if not ab.hit then return false end
	end
	return W(R.INCAPACITATED, ab.e) == true or p.falls(ab.e) or p.knocked(ab.e)
end
function p.eye_dirty()
local aa = p.EYE
	return aa.alarm ~= nil or aa.count > 0 or next(aa.dead) ~= nil or aa.case ~= nil
end

p.EYE_LAST = {}
function p.eye_fell(aa, ab, ac)
local ad = p.EYE_LAST
	local ag = ad.x and (ab - ad.x) ^ 2 + (ac - ad.y) ^ 2 > 3600
	ad.x, ad.y = ab, ac
	if not ad.down and not p.eye_dirty() then return end
	local ah, ai = pcall(vise.native.call, _ZS[1], "h->b", aa)
	if ah and ai == true then ad.down = true return end
	if ad.down or ag then
		p.eye_reset(ad.down and _ZS[211] or _ZS[212])
		ad.down = nil
	end
end


p.SIGN = { inside = false, out = 99.0, wait = nil, told = false }
p.SIGN_GAP = 1.0
function p.eye_sign(aa, ab, ac)
local ad = p.SIGN
	if aa then
		ad.out += ac
		ad.wait = nil
		if ad.out > 10.0 then ad.inside = false end
		return
	end
	ad.out = 0.0
	if ab then
		ad.inside, ad.wait = true, nil
	elseif not ad.inside then
		ad.inside = true
		ad.wait = not ad.told and (tonumber(c.LIST.restricted.seconds) or 5.0) + p.SIGN_GAP or nil
		c.show(_ZS[213])
	elseif ad.wait then
		ad.wait -= ac
		if ad.wait <= 0 then
			ad.wait, ad.told = nil, true
			c.show(_ZS[214])
		end
	end
end



p.WATCH = 3.0
function p.eye_guard(aa, ab, ac, ad, ag, ah, ai, aj, ak, al, am)
if ac.rise or ac.sit or p.falls(ac.e) or p.down(ac.e) then return end
	local an = ac.guards
	if not an then
		if not ad then return end
		if ac.busy then return end
		an = { t = 0.0, turn = 0.0, go = 0.0 }
		ac.guards = an
		ac.busy, ac.go, ac.off = true, nil, nil
		d.free(ac.e)
		p.let_go(ac.e)
		V(_ZS[215] .. p.name(ab) .. _ZS[216])
	end
	an.t = if ad then 0.0 else an.t + am
	if an.t >= p.WATCH then
		ac.guards, ac.busy = nil, nil
		if p.EYE.who == ab then ac.busy = true return end
		if not (p.CROWD.walk and ab.route and #ab.route > 0) and not ab.chair then p.back(ab, ac) end
		return
	end
	if not ad then return end
	an.turn -= am
	an.go -= am
	local ao, ap = ag - aj, ah - ak
	local aq = math.sqrt(ao * ao + ap * ap)
	if p.EYE.who == ab and aq > 3.5 then
		if an.go <= 0 then
			an.go, an.turn = 1.5, 1.5
			p.go(ac.e, ag - ao / aq * 2.0, ah - ap / aq * 2.0, ai, 1.0)
		end
	elseif an.turn <= 0 then
		an.turn = 1.0
		local as = tonumber(W(R.GET_ENTITY_HEADING, ac.e)) or 0.0
		if aq > 0.3 and (ao * -math.sin(as) + ap * math.cos(as)) / aq < 0.9 then
			pcall(vise.native.call, _ZS[217], _ZS[218], ac.e, aa, 2000, 0.0, 0.0, 0.0)
		end
	end
end
function p.eye_tick(aa, ab, ac, ad, ag)
local ah, ai = p.EYE, p.CROWD
	if not ai.react or not ai.show then return end
	local aj = p.load()[1]
	if not aj then return end
	if U(ab, ac, ad, aj.x, aj.y, aj.z) > O.leave_radius * 2 then
		if ah.alarm or ah.count > 0 or next(ah.dead) ~= nil then p.eye_reset(_ZS[219]) end
		p.SIGN.inside, p.SIGN.told, p.SIGN.wait = false, false, nil
		return
	end
	if Q.on or p.adj then return end
	if W(R.SHOOTING, aa) == true then
		if ah.shot <= 0 then ah.quiet = p.eye_quiet(aa) end
		ah.shot = 0.6
	end
	ah.t += ag
	if ah.t < 0.15 then return end
	local ak = ah.t
	ah.t = 0.0
	local al, am = ah.shot > 0, ah.boom
	ah.shot, ah.boom = math.max(0, ah.shot - ak), nil



	local an, ao = W(R.WITNESSES, aa) == true, tonumber(W(R.GET_WANTED, aa)) or 0
	local ap = S.room_at(ab, ac, ad) ~= nil
	if not ah.alarm and (ah.case or an and ap) then
		if not ah.case then
			ah.case = p.case_new(-960.0, -1240.0, ao)
			V(_ZS[220])
		end
		local aq = p.case_tick(ah.case, aa, an, ao, ak)
		if aq == _ZS[91] then
			p.eye_alarm(aa, _ZS[221], "", nil)
		elseif aq == _ZS[93] or aq == _ZS[94] then
			V(aq == _ZS[93] and string.format(_ZS[222], ah.case.down) or _ZS[223])
			ah.case = nil
		end
	end

	if al or an or ah.case then ah.stir = 15.0 elseif ah.stir then ah.stir = ah.stir > ak and ah.stir - ak or nil end
	local aq, as = p.eye_zone(ab, ac, ad)
	local at, au = nil , 0.0
	local Y = ao > 0 or S.BANG.loud ~= nil
	ah.clear = ao > 0 and 0.0 or (ah.clear or 0) + ak
	if not S.REST.closed then p.eye_sign(aq, Y or ah.alarm ~= nil, ak) end
	for Z, _ in ai.live do
		if not p.ok(_.e) or ah.dead[Z] then continue end
		local av, aw, ax = W(R.GET_ENTITY_COORDS, _.e, true)
		if type(av) ~= _ZS[5] then continue end
		local ay, az = pcall(vise.native.call, _ZS[1], "h->b", _.e)
		if ay and az == true then
			ah.dead[Z] = { x = av, y = aw, z = ax, e = _.e }
			_.busy, _.sit = true, nil
			d.free(_.e)
			P.n = 0
			V(_ZS[215] .. p.name(Z) .. _ZS[224])
			if ah.who == Z then ah.who, ah.grace, ah.seen_t, ah.away = nil, nil, 0.0, 0.0 end
			continue
		end
		if S.gar_call(_ZS[225], _ZS[226], _.e, 0) == true or p.eye_down(aa, _) then
			_.out = true
			continue
		end
		_.out = nil
		if _.sit and Y and p.EYE_GUARD[Z.kind] then p.rise(Z, _, _ZS[227]) end
		if _.rise then
			_.rise += ak
			if _.risen or _.rise > 12.0 then
				_.rise, _.risen = nil, nil
				if not ah.alarm and p.EYE_GUARD[Z.kind] then pcall(vise.native.call, _ZS[217], _ZS[218], _.e, aa, 2000, 0.0, 0.0, 0.0) end
			end
		end
		if ah.alarm then
			if not _.busy then p.eye_order(aa, Z, _)
			elseif p.EYE_GUARD[Z.kind] then
				if not _.mode then p.eye_order(aa, Z, _) else p.eye_hunt(aa, Z, _, ab, ac, ad, av, aw, ax, ak, aq) end
			end
			continue
		end
		local aA = p.EYE_GUARD[Z.kind] == true
		local aB = U(ab, ac, ad, av, aw, ax)

		if _.sit and (al and not ah.quiet and aB < 40.0 and math.abs(ad - ax) < 6.0 or S.gar_call(_ZS[61], _ZS[13], _.e, aa, true, true) == true) then
			p.rise(Z, _, _ZS[228])
		end
		if _.rise then

		elseif ah.stir and not aA then
			if p.fleeing(_.e) then
				if not _.scared then
					_.scared, _.busy, _.sit, _.go, _.off = true, true, nil, nil, nil
					d.free(_.e)
				end
			end
		elseif _.scared then
			_.scared, _.busy = nil, nil
			if not (ai.walk and Z.route and #Z.route > 0) and not Z.chair then p.back(Z, _) end
		end
		local aC = not aq and not _.scared and (aA or Z.kind == _ZS[229]) and aB < 18.0 and p.sees(_.e, aa)
		if aC then
			if at == nil or aA and (p.EYE_GUARD[at.kind] ~= true or aB < au) then at, au = Z, aB end
			if aA and _.sit then p.rise(Z, _, _ZS[230]) end
		end
		if aA then p.eye_guard(aa, Z, _, aC, ab, ac, ad, av, aw, ax, ak) end
		if am and aB < 30.0 and not _.fear then
			_.fear = p.BLAST + (aA and 0.0 or 1.0)
			V(string.format(_ZS[231], p.name(Z), _.fear))
		end
		if _.fear then
			_.fear -= ak
			if _.fear <= 0 then
				_.fear = nil
				p.eye_alarm(aa, "blast", "", Z)
				return
			end
		end
	end
	if ah.alarm then return end
	if not ah.who then p.talk(aa, ab, ac, ad) end
	if at and not ah.who then
		ah.seen_t += ak
		if ah.seen_t < 0.45 then return end
		ah.count += 1
		ah.who, ah.away = at, 0.0
		local av = p.EYE_GUARD[at.kind] == true
		ah.grace = (({ 9.0, 7.0, 5.0 })[ah.count] or 4.0) + (av and 0.0 or 5.0)
		if S.CODE.on or S.WIRE.on or S.MIR.on then ah.grace = math.min(ah.grace, 3.0) end
		local aw = ai.live[at]
		if aw then
			if not av then
				aw.busy, aw.go, aw.off = true, nil, nil
				if not aw.sit then
					d.act(aw.e, { wait = 1.5, order = function(ax)
						pcall(vise.native.call, _ZS[217], _ZS[218], ax, aa, -1, 0.0, 0.0, 0.0)
					end })
				end
			end
		end
		p.eye_say(at, ah.count > 1)
		p.SIGN.wait = nil
		P.n = 0
		V(string.format(_ZS[232], p.name(at), as, ah.count, ah.grace))
	elseif ah.who then
		if aq then
			ah.away += ak
			if ah.away > 2.0 then V(_ZS[233]) p.eye_back() end
		elseif at then
			ah.away = 0.0
			ah.grace -= ak
			if ah.grace <= 0 then p.eye_alarm(aa, _ZS[234] .. as, _ZS[235], ah.who) end
		else
			ah.away += ak * 0.25
			if ah.away > 2.5 then V(_ZS[236]) p.eye_back() end
		end
	else ah.seen_t = math.max(0, ah.seen_t - ak) end
end
function p.tick(aa, ab, ac, ad, ag)
local ah = p.CROWD
	local ai = p.load()
	if Q.on and Q.page == "npc" or p.adj then
		local aj = p.adj and p.adj.n or p.near(aa, 6.0)
		if aj then S.gar_call(_ZS[237], _ZS[238], aj.x, aj.y, aj.z + 1.15, 90, 190, 255, 1.2, 3.0) end
		local ak = ah.cur
		if ak and ak.route then
			for al, am in ak.route do S.gar_call(_ZS[237], _ZS[238], am.x, am.y, am.z - 0.7, 255, 190, 60, 1.0, 1.6) end
		end
	end
	if not ah.show then return end
	if S.REST.closed then
		for aj in table.clone(ah.live) do p.drop(aj) end
		return
	end
	if ah.walk then
		for aj, ak in ah.live do if aj.route and #aj.route > 0 and not aj.chair and not ak.busy and p.ok(ak.e) and p.adj == nil then p.walk(aj, ak, ag) end end
	end
	ah.t -= 1
	if ah.t > 0 or p.adj then return end

	ah.t = 3
	local aj, ak = {}, {}
	for al, am in ai do ak[#ak + 1] = { n = am, d = math.sqrt((ab - am.x) ^ 2 + (ac - am.y) ^ 2) + 3.0 * math.abs(ad - (am.chair and am.chair.z + 1.0 or am.z)) } end
	table.sort(ak, function(al, am) return al.d < am.d end)
	for al, am in ak do aj[am.n] = al end
	local al, am = pcall(vise.native.call, _ZS[239], "->i32")
	local an = al and type(am) == _ZS[5] and am > 0 and am < 12
	if al and am ~= ah.room and (ah.room == nil or an ~= ah.full) then P.n = 0 V(_ZS[240] .. tostring(am)) end
	ah.room, ah.full = am, an
	for ao, ap in ak do
		local aq = ap.n
		local as, at = U(ab, ac, ad, aq.x, aq.y, aq.z), ah.live[aq]
		if at and at.e and not p.ok(at.e) then at.e, at.i, at.go, at.off = nil, nil, nil, nil end
		if at and at.sit and at.e and W(R.IS_PLAYING_ANIM, at.e, at.dh, at.ch, 3) ~= true and (at.again or 0) < 20 then
			at.again = (at.again or 0) + 1
			p.sit_again(aq, at)
		end
		if as > 65.0 or aj[aq] > 46 then
			if at then p.drop(aq) end
		elseif as < 45.0 and aj[aq] <= 40 and not an and not (at and at.e) and not p.EYE.dead[aq] and p.eye_may(aq, as) and (at == nil or at.try < 3) and (math.abs(ad - aq.z) > 1.8 or math.sqrt((ab - aq.x) ^ 2 + (ac - aq.y) ^ 2) > (aq.chair and 0.5 or 1.1)) then
			p.spawn(aa, aq)
			return
		end
	end
end
end

return p
