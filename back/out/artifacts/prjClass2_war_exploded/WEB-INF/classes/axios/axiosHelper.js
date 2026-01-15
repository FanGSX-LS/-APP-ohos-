import axios from "axios";   //导入axios

axios.defaults.timeout=5000;  //配置超时5秒终止连接，单位为微秒，1000微秒=1秒
axios.defaults.baseURL = 'http://localhost:8080';//服务器端的前缀地址

export default axios; //暴露axios实例
