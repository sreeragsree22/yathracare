<?php

namespace App\Http\Controllers\Api\SuperAdmin;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class DynamicBusinessCatalogController extends Controller
{
    // Business Types
    public function indexTypes()
    {
        $types = DB::table('business_types')->orderBy('sort_order')->get();
        return response()->json(['success' => true, 'data' => $types]);
    }

    public function storeType(Request $request)
    {
        $data = $request->validate([
            'name' => 'required|string',
            'slug' => 'required|string|unique:business_types,slug',
            'description' => 'nullable|string',
            'sort_order' => 'integer',
            'is_active' => 'boolean',
            'supports_multiple_selection' => 'boolean'
        ]);

        if ($request->hasFile('icon')) {
            $data['icon'] = $request->file('icon')->store('business_types/icons', 'public');
        }
        if ($request->hasFile('image')) {
            $data['image'] = $request->file('image')->store('business_types/images', 'public');
        }

        $id = DB::table('business_types')->insertGetId(array_merge($data, [
            'created_at' => now(),
            'updated_at' => now()
        ]));

        return response()->json(['success' => true, 'message' => 'Created', 'data' => DB::table('business_types')->find($id)]);
    }

    public function updateType(Request $request, $id)
    {
        $data = $request->validate([
            'name' => 'string',
            'slug' => 'string|unique:business_types,slug,'.$id,
            'description' => 'nullable|string',
            'sort_order' => 'integer',
            'is_active' => 'boolean',
            'supports_multiple_selection' => 'boolean'
        ]);

        if ($request->hasFile('icon')) {
            $data['icon'] = $request->file('icon')->store('business_types/icons', 'public');
        }
        if ($request->hasFile('image')) {
            $data['image'] = $request->file('image')->store('business_types/images', 'public');
        }

        $data['updated_at'] = now();
        DB::table('business_types')->where('id', $id)->update($data);

        return response()->json(['success' => true, 'message' => 'Updated', 'data' => DB::table('business_types')->find($id)]);
    }

    // Fields
    public function indexFields($typeId)
    {
        $fields = DB::table('business_type_fields')->where('business_type_id', $typeId)->orderBy('sort_order')->get();
        return response()->json(['success' => true, 'data' => $fields]);
    }

    public function storeField(Request $request, $typeId)
    {
        $data = $request->validate([
            'field_key' => 'required|string',
            'label' => 'required|string',
            'data_type' => 'required|string',
            'input_type' => 'required|string',
            'is_required' => 'boolean',
            'is_multiple' => 'boolean',
            'sort_order' => 'integer'
        ]);

        $data['business_type_id'] = $typeId;
        $data['created_at'] = now();
        $data['updated_at'] = now();

        try {
            $id = DB::table('business_type_fields')->insertGetId($data);
        } catch (\Exception $e) {
            return response()->json(['success' => false, 'message' => 'Field key must be unique per business type'], 422);
        }

        return response()->json(['success' => true, 'message' => 'Field Created', 'data' => DB::table('business_type_fields')->find($id)]);
    }

    // Options
    public function indexOptions($fieldId)
    {
        $options = DB::table('business_field_options')->where('business_type_field_id', $fieldId)->orderBy('sort_order')->get();
        return response()->json(['success' => true, 'data' => $options]);
    }

    public function storeOption(Request $request, $fieldId)
    {
        $data = $request->validate([
            'option_key' => 'required|string',
            'label' => 'required|string',
            'sort_order' => 'integer'
        ]);

        $data['business_type_field_id'] = $fieldId;
        $data['created_at'] = now();
        $data['updated_at'] = now();

        $id = DB::table('business_field_options')->insertGetId($data);

        return response()->json(['success' => true, 'message' => 'Option Created', 'data' => DB::table('business_field_options')->find($id)]);
    }
}
