from flask import Flask, render_template, request, jsonify
from pathlib import Path
from datetime import datetime
import threading, time, base64, json
import cv2, numpy as np

BASE=Path(__file__).resolve().parent
for path in ['reports','logs','models']: (BASE/path).mkdir(exist_ok=True)
app=Flask(__name__)
model=None
model_error='Not loaded'
lock=threading.Lock()
last_result={"engine":"Idle","objects":[],"count":0,"message":"Camera preview runs directly in browser", "timestamp":"-"}

MAP={'bottle':'Potential bottle waste','cup':'Potential cup waste','banana':'Potential organic waste','apple':'Potential organic waste','orange':'Potential organic waste','book':'Potential paper object','backpack':'Bag-like object','handbag':'Bag-like object','person':'Person - DO NOT COLLECT','bird':'Bird - DO NOT COLLECT','dog':'Animal - DO NOT COLLECT','cat':'Animal - DO NOT COLLECT'}

def load_model():
    global model, model_error
    with lock:
        if model is not None: return True
        try:
            from ultralytics import YOLO
            local=BASE/'models'/'yolov8n.pt'
            model=YOLO(str(local) if local.exists() else 'yolov8n.pt')
            model_error='Ready'
            return True
        except Exception as e:
            model_error=str(e)[:180]
            return False

@app.get('/')
def home(): return render_template('index.html')

@app.get('/api/health')
def health():
    return jsonify(ok=True, ai_ready=model is not None, ai_error=model_error, camera='Browser-native', version='1.0')

@app.post('/api/analyze')
def analyze():
    global last_result
    data=request.get_json(silent=True) or {}
    raw=data.get('image','')
    if not raw or len(raw)>6_000_000: return jsonify(error='Missing or oversized frame'),400
    try:
        encoded=raw.split(',',1)[-1]
        frame=cv2.imdecode(np.frombuffer(base64.b64decode(encoded),np.uint8),cv2.IMREAD_COLOR)
        if frame is None: raise ValueError('Invalid image')
        # Preserve browser frame without adding expensive MJPEG transport.
        if not load_model():
            return jsonify(error='AI unavailable. Run INSTALL_AI.bat. '+model_error),503
        with lock:
            predictions=model.predict(frame, imgsz=416, conf=.30, verbose=False, device='cpu')[0]
        items=[]
        for b in predictions.boxes:
            label=predictions.names[int(b.cls[0])]
            confidence=round(float(b.conf[0])*100,1)
            xyxy=[round(float(v),1) for v in b.xyxy[0].tolist()]
            items.append({'label':label,'confidence':confidence,'box':xyxy,'classification':MAP.get(label,'Recognized object (waste status unverified)'),'collectable':label in ('bottle','cup','banana','apple','orange')})
        result={'engine':'YOLOv8n / COCO 80 classes','objects':items,'count':len(items),'timestamp':datetime.now().strftime('%H:%M:%S'),'message':'Detection is not proof an object is floating or waste'}
        last_result=result
        return jsonify(result)
    except Exception as e:
        return jsonify(error=str(e)[:250]),500

@app.post('/api/report')
def report():
    data=request.get_json(silent=True) or {}
    data['generated_at']=datetime.now().isoformat(timespec='seconds')
    name='demo_'+datetime.now().strftime('%Y%m%d_%H%M%S')+'.json'
    (BASE/'reports'/name).write_text(json.dumps(data,indent=2),encoding='utf-8')
    return jsonify(ok=True,file=name)

if __name__=='__main__':
    print('Dashboard: http://127.0.0.1:5000')
    app.run(host='127.0.0.1',port=5000,debug=False,threaded=True,use_reloader=False)
