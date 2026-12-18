import unittest,tempfile,time
from concurrent.futures import ThreadPoolExecutor
from unittest.mock import patch
import live

class MatchTest(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        live.db=self.tmp.name+'/test.sqlite'
        live.staff='test'
        live.setup()
        self.data=dict(session='a'*32,owner='x'*32,match='match',keys=['A-1-1'])
        self.other=dict(self.data,session='b'*32,owner='y'*32)
        self.ticket=dict(code='NZ-sample',match_title='Game',match_id='match',section_id='A',seat_row=1,seat_number=1,kickoff=int(time.time()*1000)+3600000)
    def book(self):
        live.run('book',dict(self.data,tickets=[self.ticket]))
    def test_race(self):
        def attempt(body):
            try: live.run('hold',body);return 1
            except (live.Conflict,live.sqlite3.IntegrityError):return 0
        with ThreadPoolExecutor(2) as pool:
            self.assertEqual(sum(pool.map(attempt,[self.data,self.other])),1)
    def test_expiry(self):
        live.run('hold',self.data)
        self.assertEqual(live.run('state',self.other)['held'],['A-1-1'])
        with patch('live.time.time',return_value=time.time()+601):
            with self.assertRaises(live.Conflict):self.book()
            live.run('hold',self.other)
    def test_gate(self):
        live.run('hold',self.data)
        self.book()
        with self.assertRaises(live.Conflict):live.run('hold',self.other)
        with self.assertRaises(PermissionError):live.run('stats',self.other)
        gate=dict(self.other,staff='test',code='NZ-sample')
        self.assertFalse(live.run('scan',dict(gate,match='wrong')))
        with ThreadPoolExecutor(2) as pool:
            results=list(pool.map(lambda _:live.run('scan',gate),range(2)))
        self.assertEqual(sum(r['used'] is None for r in results),1)
        self.assertEqual(live.run('stats',gate)['rows'][0][1:4],(5000,1,1))
        with self.assertRaises(live.Conflict):live.run('cancel',dict(self.data,code='NZ-sample'))
    def test_release(self):
        live.run('hold',self.data)
        live.run('hold',dict(self.data,keys=[]))
        live.run('hold',self.other)
        self.assertEqual(live.run('state',self.data)['held'],['A-1-1'])
    def test_staff_feed(self):
        data=dict(self.data,home='Newroz',away='Test',h=1,a=0,phase='Live',kickoff=1900000000000,note="Goal")
        with self.assertRaises(PermissionError):
            live.run('publish',data)
        live.run('publish',dict(data,staff='test'))
        live.run('publish',dict(data,staff='test',phase='Full-time'))
        items=live.run('feed',self.other)['items']
        self.assertEqual([i['phase'] for i in items],['Full-time','Live'])
        self.assertNotIn('staff',items[0])
        self.assertNotIn('owner',items[0])
    def test_push_translations(self):
        from unittest.mock import MagicMock, patch
        firebase=MagicMock()
        msg=firebase.messaging
        msg.Message.side_effect=lambda **kwargs:kwargs
        msg.Notification.side_effect=lambda **kwargs:kwargs
        with patch.dict('sys.modules',firebase_admin=firebase),patch.dict('os.environ',GOOGLE_APPLICATION_CREDENTIALS='mock'):
            live.send_push(dict(home='Newroz',away='A',h=1,a=0,phase='Full-time',note=''))
        sent=[call.args[0] for call in msg.send.call_args_list]
        self.assertEqual([r['topic'] for r in sent],['newroz_scores','newroz_scores_ku','newroz_scores_ar'])
        self.assertEqual([r['notification']['body'] for r in sent],['Full-time','کۆتایی یاری','نهاية المباراة'])
