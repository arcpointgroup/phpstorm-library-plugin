<?php

declare(strict_types=1);

if (extension_loaded('swisseph3')) {
    $extension = new ReflectionExtension('swisseph3');
    $constants = $extension->getConstants();
    $functions = array_keys($extension->getFunctions());
} else {
    $path = isset($argv[1]) ? rtrim($argv[1], '/') . '/' : __DIR__ . '/../plugin/swephp/';

    require $path . 'constants.stub.php';
    require $path . 'swisseph3.stub.php';
    require $path . 'swisseph3_context.stub.php';

    $constants = get_defined_constants(true)['user'];
    $functions = get_defined_functions()['user'];
}

function exportSignature(ReflectionFunctionAbstract $function): array
{
    $parameters = [];

    foreach ($function->getParameters() as $parameter) {
        $parameters[] = [
            'name' => $parameter->getName(),
            'type' => (string) $parameter->getType(),
            'nullable' => $parameter->allowsNull(),
            'optional' => $parameter->isOptional(),
            'reference' => $parameter->isPassedByReference(),
            'variadic' => $parameter->isVariadic(),
            'default' => $parameter->isOptional()
                && $parameter->isDefaultValueAvailable()
                    ? $parameter->getDefaultValue()
                    : null,
        ];
    }

    return [
        'required' => $function->getNumberOfRequiredParameters(),
        'return' => (string) $function->getReturnType(),
        'parameters' => $parameters,
    ];
}

$api = [
    'constants' => $constants,
    'functions' => [],
    'methods' => [],
];

foreach ($functions as $name) {
    if (str_starts_with($name, 'swe_')) {
        $api['functions'][$name] =
            exportSignature(new ReflectionFunction($name));
    }
}

$class = new ReflectionClass('Swisseph3\Context');

foreach ($class->getMethods(ReflectionMethod::IS_PUBLIC) as $method) {
    $api['methods'][$method->getName()] = exportSignature($method);
}

ksort($api['constants']);
ksort($api['functions']);
ksort($api['methods']);

foreach ($api as $category => $entries) {
    fprintf(STDERR, "%-12s %d\n", $category, count($entries));
}

echo json_encode(
    $api,
    JSON_PRETTY_PRINT |
    JSON_PRESERVE_ZERO_FRACTION |
    JSON_THROW_ON_ERROR
), PHP_EOL;
